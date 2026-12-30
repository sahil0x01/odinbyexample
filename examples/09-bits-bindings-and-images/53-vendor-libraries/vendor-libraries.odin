package main

import "core:fmt"
import rl "vendor:raylib"

// vendor: is a library collection that ships with the compiler:
// raylib, sdl2, glfw, stb, cgltf and others are all under it, already
// bound and ready to link. No package manager step is involved; the
// path is resolved from the compiler's own vendor directory.
main :: proc() {
	rl.SetTraceLogLevel(.NONE) // silence raylib's INFO log; .WARNING is quieter
	rl.InitWindow(320, 240, "Odin by Example")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)

	// A window loop: draw, then hand the frame over. The example closes
	// itself after three frames so it can run unattended.
	frames := 0
	for !rl.WindowShouldClose() && frames < 3 {
		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)
		rl.DrawText("Hellope", 12, 12, 20, rl.RAYWHITE)
		rl.EndDrawing()
		frames += 1
	}

	version := fmt.tprintf("%d.%d.%d", rl.VERSION_MAJOR, rl.VERSION_MINOR, rl.VERSION_PATCH)
	fmt.println("raylib", version, "drew", frames, "frames")
}
