# BVHView

BVHView is a simple [.bvh animation file format](https://research.cs.wisc.edu/graphics/Courses/cs-838-1999/Jeff/BVH.html) viewer built using [raylib](https://www.raylib.com/).



https://github.com/orangeduck/BVHView/assets/177299/9f976284-02c1-4a14-bca4-b8b3d7c9a774



* [Download (Windows)](https://theorangeduck.com/media/uploads/BVHView/bvhview.zip)
* [Project Page](https://theorangeduck.com/page/bvhview)
* [Web Demo](https://theorangeduck.com/media/uploads/BVHView/bvhview.html)

# Building

## Windows

Download and install [MinGW](https://www.mingw-w64.org/) in some form. Perhaps [w64devkit](https://www.mingw-w64.org/downloads/#w64devkit) or [MSYS2](https://www.mingw-w64.org/downloads/#msys2).

Download [raylib](https://github.com/raysan5/raylib) into `C:/raylib/raylib`.

Download [raygui](https://github.com/raysan5/raygui) into `C:/raylib/raygui`.

Build raylib by going to `C:/raylib/raylib/src` and running `make`.

Download this repo and run `make` in the main directory to build `bvhview.exe`.

To build a release version with optimizations enabled and no console window run `make BUILD_MODE=RELEASE` in the main directory instead.

## macOS

Install the Xcode command line tools (or an alternative toolchain such as Homebrew’s GCC/Clang) so `make` and `clang` are available.

Download [raylib](https://github.com/raysan5/raylib) into `~/raylib/raylib`.

Download [raygui](https://github.com/raysan5/raygui) into `~/raylib/raygui`.

Build raylib by going to `~/raylib/raylib/src` and running `make PLATFORM=PLATFORM_DESKTOP`.

Download this repo and run `make` in the main directory to build `bvhview`.

To build a release version with optimizations enabled run `make BUILD_MODE=RELEASE` in the main directory instead.

To build a normal macOS app bundle, run `make macos-app`. This creates `BVHView.app` in the repo using the existing `bvhview.ico` as the app icon.

To install the app bundle for the current user, run `make macos-install`. This copies `BVHView.app` to `~/Applications/BVHView.app`.

To build the app bundle with the interactive Quick Look extension for `.bvh` files, run `make macos-quicklook`. This requires a web build of raylib at `~/raylib/raylib/src/libraylib.web.a`.

For local distribution testing, run `make macos-sign` to ad-hoc sign the app bundle. To sign with a Developer ID certificate, pass `MACOS_SIGN_IDENTITY`, for example `make macos-sign MACOS_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"`. Notarized public distribution still requires Apple Developer credentials and Apple's notarization flow.

## Linux

Download [raylib](https://github.com/raysan5/raylib) into `~/raylib/raylib`.

Download [raygui](https://github.com/raysan5/raygui) into `~/raylib/raygui`.

Follow [this guide](https://github.com/raysan5/raylib/wiki/Working-on-GNU-Linux) to install any dependencies. 

Build raylib by going to `~/raylib/raylib/src` and running `make`.

Download this repo and run `make` in the main directory to build `bvhview`.

To build a release version with optimizations enabled run `make BUILD_MODE=RELEASE` in the main directory instead.

## Other

For other platforms you should be able to build BVHView by hacking the `Makefile` a bit. Contributions here welcome.
