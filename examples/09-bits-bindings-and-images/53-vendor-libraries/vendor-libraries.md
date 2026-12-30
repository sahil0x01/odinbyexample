---
title: Vendor libraries
slug: vendor-libraries
chapter: bits-bindings-and-images
order: 4
run: odin run vendor-libraries.odin -file
display: true
gotcha: "`vendor:` packages need the window to be initialised before any drawing call, and `InitWindow` must be matched by `CloseWindow` (the `defer` here) or the process exits without tearing down the window; raylib's INFO log goes to stdout, so `SetTraceLogLevel(.NONE)` before `InitWindow` is what keeps this page's output to a single line."
glossary: [vendor-packages, raylib]
related: [foreign-imports, packages-and-imports]
odin: dev-2026-12
---

The compiler ships a `vendor:` collection of third-party libraries with bindings already written: raylib for windows and drawing, SDL2 and GLFW for input and context, stb for image and font loading, cgltf for glTF, and more. Importing `vendor:raylib` links the library; there is no package manager step. This program opens a window, draws "Hellope" for three frames, and closes.

<!-- code: vendor-libraries.odin -->
<!-- output: output.txt -->

`vendor:raylib` resolves like `core:fmt` does: to a folder next to the compiler's `core` directory. `rl.InitWindow(320, 240, title)` creates the window and the OpenGL context; every call before it that needs a context would fail. `rl.WindowShouldClose()` returns true when the user clicks the close button, and the loop here also stops after three frames so that the page can be verified without a person at the keyboard. `rl.BeginDrawing`, `ClearBackground`, `DrawText` and `rl.EndDrawing` are the whole immediate-mode cycle.

`SetTraceLogLevel(.NONE)` is set before `InitWindow` because raylib prints a ten-line banner about the display, the GL driver and loaded modules by default; `.WARNING` or `.ERROR` are the usual choices in a real program. `rl.CloseWindow` runs through a `defer` so the window is torn down on every exit path. The version constants `rl.VERSION_MAJOR`, `VERSION_MINOR` and `VERSION_PATCH` are compile-time values from the binding, which is why the printed version follows the compiler's vendored copy.

This example is marked as needing a display in its front matter, so `verify.sh` builds it everywhere but only runs it when `--display` is passed. Views and other native libraries that require a main thread on macOS should be initialised in `main` as above. A pure-compute vendor library such as `vendor:stb` or `vendor:cgltf` runs anywhere; the shape of the import and the call is the same.
