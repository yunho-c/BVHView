PLATFORM ?= PLATFORM_DESKTOP
.DEFAULT_GOAL := all
BUILD_MODE ?= DEBUG
DEFINES = -D _DEFAULT_SOURCE -D RAYLIB_BUILD_MODE=$(BUILD_MODE) -D $(PLATFORM)
PLATFORM_OS ?= $(shell uname)
APP_NAME ?= BVHView
ICON_SOURCE ?= bvhview.ico
MACOS_APP_BUNDLE ?= $(APP_NAME).app
MACOS_INSTALL_DIR ?= $(HOME)/Applications
MACOS_SIGN_IDENTITY ?= -

ifeq ($(PLATFORM_OS),Darwin)
include macos/quicklook.mk
endif

ifeq ($(PLATFORM),PLATFORM_DESKTOP)
    
    CC = gcc

    ifeq ($(PLATFORM_OS),Darwin) # macOS settings
        EXT=
        RAYLIB_DIR = ~/raylib
        INCLUDE_DIR = -I ./ -I $(RAYLIB_DIR)/raylib/src -I $(RAYLIB_DIR)/raygui/src
        LIBRARY_DIR = -L $(RAYLIB_DIR)/raylib/src
        APP_CFLAGS = -D_DEFAULT_SOURCE -DPLATFORM_DESKTOP -Wall -D NDEBUG -O3 $(INCLUDE_DIR) $(LIBRARY_DIR)
        ifeq ($(BUILD_MODE),RELEASE)
            CFLAGS = -D_DEFAULT_SOURCE -DPLATFORM_DESKTOP -Wall -D NDEBUG -O3 $(INCLUDE_DIR) $(LIBRARY_DIR)
        else
            CFLAGS = -D_DEFAULT_SOURCE -DPLATFORM_DESKTOP -Wall -g $(INCLUDE_DIR) $(LIBRARY_DIR)
        endif
        LIBS = -lraylib -framework OpenGL -framework Cocoa  -framework IOKit -framework CoreVideo
    endif

    ifeq ($(findstring Linux,$(PLATFORM_OS)),Linux)
        EXT=
        RAYLIB_DIR = ~/raylib
        INCLUDE_DIR = -I ./ -I $(RAYLIB_DIR)/raylib/src -I $(RAYLIB_DIR)/raygui/src
        LIBRARY_DIR = -L $(RAYLIB_DIR)/raylib/src
        ifeq ($(BUILD_MODE),RELEASE)
            CFLAGS ?= $(DEFINES) -Wall -Wno-format-truncation -D NDEBUG -O3 $(INCLUDE_DIR) $(LIBRARY_DIR)
        else
            CFLAGS ?= $(DEFINES) -Wall -Wno-format-truncation -g $(INCLUDE_DIR) $(LIBRARY_DIR)
        endif
        LIBS = -lraylib -lGL -lm
    endif
    
    ifeq ($(findstring MINGW,$(PLATFORM_OS)),MINGW)
        EXT = .exe
        RAYLIB_DIR = C:/raylib
        INCLUDE_DIR = -I ./ -I $(RAYLIB_DIR)/raylib/src -I $(RAYLIB_DIR)/raygui/src
        LIBRARY_DIR = -L $(RAYLIB_DIR)/raylib/src
        ifeq ($(BUILD_MODE),RELEASE)
            CFLAGS ?= bvhview.res $(DEFINES) -Wall -mwindows -D NDEBUG -O3 $(INCLUDE_DIR) $(LIBRARY_DIR) 
        else
            CFLAGS ?= bvhview.res $(DEFINES) -Wall -g $(INCLUDE_DIR) $(LIBRARY_DIR)
        endif
        LIBS = -lraylib -lopengl32 -lgdi32 -lwinmm
    endif

endif

ifeq ($(PLATFORM),PLATFORM_WEB)
    CC = emcc
    EXT = .html
    RAYLIB_DIR = C:/raylib
    INCLUDE_DIR = -I ./ -I $(RAYLIB_DIR)/raylib/src -I $(RAYLIB_DIR)/raygui/src
    LIBRARY_DIR = -L $(RAYLIB_DIR)/raylib/src
    ifeq ($(BUILD_MODE),RELEASE)
        CFLAGS ?= $(DEFINES) $(RAYLIB_DIR)/raylib/src/libraylib.web.a -Os -s USE_GLFW=3 -s FORCE_FILESYSTEM=1 -s MAX_WEBGL_VERSION=2 -s ALLOW_MEMORY_GROWTH=1 --shell-file ./shell.html $(INCLUDE_DIR) $(LIBRARY_DIR)
    else
        CFLAGS ?= $(DEFINES) $(RAYLIB_DIR)/raylib/src/libraylib.web.a -Os -s ASSERTIONS -s USE_GLFW=3 -s FORCE_FILESYSTEM=1 -s MAX_WEBGL_VERSION=2 -s ALLOW_MEMORY_GROWTH=1 --shell-file ./shell.html $(INCLUDE_DIR) $(LIBRARY_DIR)
    endif
endif

.PHONY: all
.PHONY: macos-app macos-install macos-sign macos-clean

all: bvhview

bvhview: bvhview.c
	$(CC) -o $@$(EXT) bvhview.c $(CFLAGS) $(LIBS) 

clean:
	rm -f bvhview$(EXT)

ifneq ($(PLATFORM_OS),Darwin)

macos-app macos-install macos-sign macos-quicklook:
	$(error macOS app bundle targets require PLATFORM_OS=Darwin)

else

macos-app: bvhview.c macos/Info.plist $(ICON_SOURCE)
	@rm -rf "$(MACOS_APP_BUNDLE)"
	@mkdir -p "$(MACOS_APP_BUNDLE)/Contents/MacOS" "$(MACOS_APP_BUNDLE)/Contents/Resources"
	$(CC) -o "$(MACOS_APP_BUNDLE)/Contents/MacOS/$(APP_NAME)" bvhview.c $(APP_CFLAGS) $(LIBS)
	@cp macos/Info.plist "$(MACOS_APP_BUNDLE)/Contents/Info.plist"
	@magick "$(ICON_SOURCE)[5]" "$(MACOS_APP_BUNDLE)/Contents/Resources/$(APP_NAME).png"
	@TMPDIR=/private/tmp sips -s format icns "$(MACOS_APP_BUNDLE)/Contents/Resources/$(APP_NAME).png" --out "$(MACOS_APP_BUNDLE)/Contents/Resources/$(APP_NAME).icns"
	@rm -f "$(MACOS_APP_BUNDLE)/Contents/Resources/$(APP_NAME).png"

macos-install: macos-sign
	@mkdir -p "$(MACOS_INSTALL_DIR)"
	@rm -rf "$(MACOS_INSTALL_DIR)/$(MACOS_APP_BUNDLE)"
	@cp -R "$(MACOS_APP_BUNDLE)" "$(MACOS_INSTALL_DIR)/"

macos-sign: macos-quicklook
	codesign --force --sign "$(MACOS_SIGN_IDENTITY)" --entitlements macos/QuickLook/Entitlements.plist "$(MACOS_APP_BUNDLE)/Contents/PlugIns/$(MACOS_QUICKLOOK_NAME).appex"
	codesign --force --sign "$(MACOS_SIGN_IDENTITY)" --entitlements macos/Entitlements.plist "$(MACOS_APP_BUNDLE)"

endif

macos-clean:
	rm -rf "$(MACOS_APP_BUNDLE)" "$(MACOS_BUILD_DIR)"
