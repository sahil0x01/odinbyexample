package main

import "core:fmt"
import "core:image"
import png "core:image/png"
import "core:os"
import "core:path/filepath"

main :: proc() {
	// An RGBA image is one [4]u8 per pixel: red, green, blue, alpha.
	// Build an 8x8 gradient.
	width, height := 8, 8
	pixels := make([][4]u8, width * height)
	defer delete(pixels)
	for y in 0..<height {
		for x in 0..<width {
			pixels[y * width + x] = [4]u8{u8(x * 32), u8(y * 32), 128, 255}
		}
	}

	// pixels_to_image wraps the slice: it copies nothing and does not
	// take ownership, so keep `pixels` alive while the image is used.
	img, ok := image.pixels_to_image(pixels, width, height)
	fmt.println("image:", img.width, "x", img.height, "channels:", img.channels, "| ok:", ok)

	// Encode to a PNG in memory. The dynamic array grows from the
	// context allocator and is yours to delete.
	png_bytes: [dynamic]byte
	err := png.save_to_buffer(&png_bytes, &img)
	defer delete(png_bytes)
	fmt.println("encode error:", err, "| bytes:", len(png_bytes), "| starts with PNG magic:", png_bytes[0] == 0x89 && png_bytes[1] == 'P')

	// Or write straight to a file. The path is in the temp directory
	// so the example leaves nothing behind.
	dir, _ := os.temp_dir(context.allocator)
	defer delete(dir)
	path, _ := filepath.join({dir, "odinbyexample-example.png"}, context.allocator)
	defer delete(path)
	defer os.remove(path)
	fmt.println("save error:", png.save_to_file(path, &img))

	// Loading goes the other way: png.load_from_file allocates the
	// ^Image and its pixels with the allocator you pass, so this one
	// is destroyed with image.destroy.
	loaded, load_err := png.load_from_file(path, allocator = context.allocator)
	fmt.println("load error:", load_err)
	if load_err == nil {
		defer image.destroy(loaded)
		fmt.println("loaded:", loaded.width, "x", loaded.height, "channels:", loaded.channels, "| first pixel matches:", loaded.pixels[0] == img.pixels[0])
	}
}
