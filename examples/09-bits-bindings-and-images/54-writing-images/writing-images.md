---
title: Writing images
slug: writing-images
chapter: bits-bindings-and-images
order: 5
run: odin run writing-images.odin -file
gotcha: "`image.pixels_to_image` wraps the pixel slice without copying and does not heap-allocate the `Image`, so calling `image.destroy(&img)` on it frees memory it does not own and then frees a stack pointer — the process aborts at exit; only destroy `^Image` values returned by loaders such as `png.load_from_file`."
glossary: [image, png]
related: [files-and-paths, memory-operations]
odin: dev-2026-12
---

`core:image` is a small in-memory raster image: a width, a height, a channel count and a `[dynamic]byte` of pixels. The subpackages `core:image/png`, `jpeg`, `bmp`, `qoi` and others register loaders and encoders. This program builds an 8x8 RGBA gradient, encodes it to PNG in memory and to a file, then loads it back and checks the round trip.

<!-- code: writing-images.odin -->
<!-- output: output.txt -->

The pixels are `[][4]u8`: one 4-element array per pixel in red, green, blue, alpha order. `image.pixels_to_image(pixels, width, height)` checks that the slice length equals `width * height` and returns the `Image` by value — with `pixels` as its backing store, no copy. That means the pixel slice must outlive the image (the `defer delete(pixels)` in `main` runs after everything here), and it is why `image.destroy` must not be called on this `Image`: it would free and zero memory that belongs to your slice.

`png.save_to_buffer(&png_bytes, &img)` appends the encoded PNG to a `[dynamic]byte`; the first four bytes are the PNG magic `0x89 'P' 'N' 'G'`. `png.save_to_file(path, &img)` writes the same encoding to disk. Importing `core:image/png` is what registers the encoder and the loader with `core:image`, which is why the import is not marked unused even though the calls are qualified `png.`. A PNG of this simple gradient is tiny, but the header and the compressed stream account for the 93 bytes.

Reading back is the reverse: `png.load_from_file(path, allocator = context.allocator)` allocates the `^Image` and its pixel buffer from the allocator you pass, and returns an error value instead of panicking. That image *is* owned, so `defer image.destroy(loaded)` is correct for it, and the round-trip check compares the first pixel with the one we wrote. Use `image.load(path)` to let the file's first bytes pick the decoder. `image.to_rgb` and `to_rgba` convert channel layouts before encoding if a consumer needs a specific one.
