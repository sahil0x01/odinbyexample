package main

import "core:fmt"

// A #soa array stores one slice per field instead of an array of
// structs. Iteration still looks like a slice of structs.
Vec2 :: struct {
	x, y: f32,
}

main :: proc() {
	// #soa[dynamic]T behaves like [dynamic]T, with parallel storage.
	points: #soa[dynamic]Vec2
	defer delete_soa(points)

	append_soa(&points, Vec2{1, 2}, Vec2{3, 4})
	append_soa(&points, Vec2{5, 6})
	fmt.println("count:", len(points), "| x slice:", points.x[:])
	fmt.println("y of second point:", points.y[1], "| whole:", points[1])

	// Reading and writing by field: the x values are contiguous, which
	// is what a SIMD pass or a cache-friendly loop wants.
	for &p in points {
		p.y *= 2
	}
	fmt.println("after doubling y:", points.y[:])

	// A fixed-length #soa array: the length is part of the type.
	line: #soa[3]Vec2
	line.x[0] = 10
	line[1] = Vec2{20, 30}
	fmt.println("line:", line.x[:], line.y[:], "| size:", size_of(line))

	// soa_zip builds a temporary soa view over separate slices. The
	// slices keep their own storage; nothing is copied.
	xs := []f32{1, 2, 3}
	ys := []f32{10, 20, 30}
	for v, i in soa_zip(x = xs, y = ys) {
		fmt.println("zipped", i, "=", v, "sum:", v.x + v.y)
	}
}
