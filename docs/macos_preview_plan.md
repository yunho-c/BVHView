# Interactive macOS Quick Look Preview Plan

## Summary

BVHView can support interactive Quick Look previews by shipping a modern macOS Quick Look Preview Extension inside `BVHView.app`. The selected v1 approach is to reuse the existing web/wasm BVHView build inside a native `WKWebView` preview extension. This gives Quick Look a scrubable, playable preview while keeping the current BVHView UI and renderer as the source of truth.

The extension should be embedded at:

```text
BVHView.app/Contents/PlugIns/BVHViewQuickLook.appex
```

## Architecture Options

### Option A: Native preview

Extract BVH parsing/sampling into a small reusable C core and build a Swift/AppKit preview UI around SceneKit, Metal, or custom drawing.

Pros:
- Best long-term native macOS integration.
- Smaller Quick Look runtime than wasm.
- Cleaner path to thumbnails.

Cons:
- Requires a second renderer.
- More upfront refactoring.
- Harder to match BVHView's current controls and look.

### Option B: Web preview reuse

Build BVHView for wasm and host it in a `WKWebView` inside a Quick Look Preview Extension. The native extension reads the selected `.bvh` file and passes it to the web runtime, which writes it into Emscripten's filesystem and calls into the existing C loading path.

Pros:
- Best route to an interactive, scrubable preview quickly.
- Reuses the current BVHView renderer, controls, and playback behavior.
- Avoids maintaining two animation preview implementations.

Cons:
- Depends on Emscripten web assets.
- The preview extension has a larger payload.
- Large BVH files may make native-to-JavaScript injection expensive.

### Option C: Raylib reuse inside the extension

Try to adapt the desktop raylib viewer directly to the Quick Look extension host.

Pros:
- Reuses the desktop renderer.
- Avoids wasm.

Cons:
- Highest lifecycle risk because raylib expects to own a window/render loop.
- App extension constraints make this fragile.
- Harder to debug and package cleanly.

## Selected v1

Use **Option B: Web preview reuse**.

The v1 feature should:
- Register `.bvh` as `com.orangeduck.bvh`.
- Build a Quick Look Preview Extension containing a `WKWebView`.
- Bundle `bvhview.html`, `bvhview.js`, and `bvhview.wasm` inside the extension.
- Load the previewed `.bvh` file automatically.
- Preserve BVHView's current interactive UI, including playback, scrubbing, camera controls, and render controls.

## Follow-Up Improvements

- Move file transfer from base64 JavaScript injection to a temporary-file or custom URL-scheme bridge if large BVH files become a problem.
- Add a separate `QLThumbnailProvider` for Finder thumbnails.
- Revisit Option A if a smaller, more native preview becomes more important than exact UI reuse.
