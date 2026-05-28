MACOS_BUILD_DIR ?= macos/build
MACOS_QUICKLOOK_NAME ?= BVHViewQuickLook
MACOS_QUICKLOOK_BUNDLE ?= $(MACOS_BUILD_DIR)/$(MACOS_QUICKLOOK_NAME).appex
MACOS_QUICKLOOK_SOURCE ?= macos/QuickLook/PreviewViewController.swift
MACOS_QUICKLOOK_INFO ?= macos/QuickLook/Info.plist
MACOS_QUICKLOOK_SHELL ?= macos/QuickLook/Web/shell.html
MACOS_QUICKLOOK_WEB_DIR ?= $(MACOS_BUILD_DIR)/Web
MACOS_QUICKLOOK_WEB_HTML ?= $(MACOS_QUICKLOOK_WEB_DIR)/bvhview.html
MACOS_WEB_RAYLIB_DIR ?= $(HOME)/raylib
MACOS_EM_CACHE ?= $(CURDIR)/$(MACOS_BUILD_DIR)/em-cache
MACOS_RAYLIB_WEB_BUILD_DIR ?= $(MACOS_BUILD_DIR)/raylib-web
MACOS_RAYLIB_WEB_A ?= $(MACOS_RAYLIB_WEB_BUILD_DIR)/libraylib.web.a
MACOS_RAYLIB_WEB_OBJECTS = \
	$(MACOS_RAYLIB_WEB_BUILD_DIR)/rcore.o \
	$(MACOS_RAYLIB_WEB_BUILD_DIR)/rshapes.o \
	$(MACOS_RAYLIB_WEB_BUILD_DIR)/rtextures.o \
	$(MACOS_RAYLIB_WEB_BUILD_DIR)/rtext.o \
	$(MACOS_RAYLIB_WEB_BUILD_DIR)/utils.o \
	$(MACOS_RAYLIB_WEB_BUILD_DIR)/rmodels.o \
	$(MACOS_RAYLIB_WEB_BUILD_DIR)/raudio.o

.PHONY: macos-quicklook

macos-quicklook: macos-app $(MACOS_QUICKLOOK_BUNDLE)
	@mkdir -p "$(MACOS_APP_BUNDLE)/Contents/PlugIns"
	@rm -rf "$(MACOS_APP_BUNDLE)/Contents/PlugIns/$(MACOS_QUICKLOOK_NAME).appex"
	@cp -R "$(MACOS_QUICKLOOK_BUNDLE)" "$(MACOS_APP_BUNDLE)/Contents/PlugIns/"

$(MACOS_QUICKLOOK_BUNDLE): $(MACOS_QUICKLOOK_SOURCE) $(MACOS_QUICKLOOK_INFO) $(MACOS_QUICKLOOK_WEB_HTML)
	@rm -rf "$@"
	@mkdir -p "$@/Contents/MacOS" "$@/Contents/Resources"
	@cp "$(MACOS_QUICKLOOK_INFO)" "$@/Contents/Info.plist"
	@cp -R "$(MACOS_QUICKLOOK_WEB_DIR)" "$@/Contents/Resources/Web"
	@env CLANG_MODULE_CACHE_PATH="$(MACOS_BUILD_DIR)/ModuleCache" \
		SWIFT_MODULE_CACHE_PATH="$(MACOS_BUILD_DIR)/ModuleCache" \
		swiftc -parse-as-library -application-extension \
		-module-name "$(MACOS_QUICKLOOK_NAME)" \
		"$(MACOS_QUICKLOOK_SOURCE)" \
		-framework AppKit -framework QuickLookUI -framework WebKit \
		-o "$@/Contents/MacOS/$(MACOS_QUICKLOOK_NAME)" \
		-Xlinker -e -Xlinker _NSExtensionMain

$(MACOS_RAYLIB_WEB_BUILD_DIR)/%.o: $(MACOS_WEB_RAYLIB_DIR)/raylib/src/%.c
	@mkdir -p "$(MACOS_RAYLIB_WEB_BUILD_DIR)" "$(MACOS_EM_CACHE)"
	EM_CACHE="$(MACOS_EM_CACHE)" emcc -c "$<" -o "$@" \
		-Wall -D_GNU_SOURCE -DPLATFORM_WEB -DGRAPHICS_API_OPENGL_ES2 \
		-Wno-missing-braces -Werror=pointer-arith -fno-strict-aliasing \
		-std=gnu99 -Os -I"$(MACOS_WEB_RAYLIB_DIR)/raylib/src" \
		-I"$(MACOS_WEB_RAYLIB_DIR)/raylib/src/external/glfw/include"

$(MACOS_RAYLIB_WEB_A): $(MACOS_RAYLIB_WEB_OBJECTS)
	emar rcs "$@" $(MACOS_RAYLIB_WEB_OBJECTS)

$(MACOS_QUICKLOOK_WEB_HTML): bvhview.c $(MACOS_QUICKLOOK_SHELL) $(MACOS_RAYLIB_WEB_A)
	@mkdir -p "$(MACOS_QUICKLOOK_WEB_DIR)" "$(MACOS_EM_CACHE)"
	EM_CACHE="$(MACOS_EM_CACHE)" emcc -o "$@" bvhview.c \
		-D_DEFAULT_SOURCE -DRAYLIB_BUILD_MODE=RELEASE -DPLATFORM_WEB \
		"$(MACOS_RAYLIB_WEB_A)" \
		-Os -s USE_GLFW=3 -s FORCE_FILESYSTEM=1 -s MAX_WEBGL_VERSION=2 \
		-s ALLOW_MEMORY_GROWTH=1 \
		-s EXPORTED_RUNTIME_METHODS='["FS","ccall"]' \
		-s EXPORTED_FUNCTIONS='["_main","_BVHViewLoadFile"]' \
		--shell-file "$(MACOS_QUICKLOOK_SHELL)" \
		-I ./ -I "$(MACOS_WEB_RAYLIB_DIR)/raylib/src" -I "$(MACOS_WEB_RAYLIB_DIR)/raygui/src"
