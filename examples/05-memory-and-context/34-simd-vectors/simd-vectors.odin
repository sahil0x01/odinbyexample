package main

import "core:fmt"
import "core:simd"

main :: proc() {
	// #simd[N]T is a fixed vector of N lanes of T. Operations on it
	// apply to every lane at once.
	a := #simd[4]f32{1, 2, 3, 4}
	b := #simd[4]f32{10, 20, 30, 40}
	fmt.println("a + b =", a + b)
	fmt.println("a * 2 =", a * 2, "| b - a =", b - a)

	// Lanes are read with extract and replaced with replace; the
	// vector is not indexable. to_array copies the whole thing.
	fmt.println("lane 2:", simd.extract(a, 2), "| as array:", simd.to_array(a))
	a = simd.replace(a, 0, 99)
	fmt.println("after replacing lane 0:", a)

	// Horizontal reductions combine all lanes into one value.
	fmt.println("sum:", simd.reduce_add_ordered(a), "| max:", simd.reduce_max(a), "| min:", simd.reduce_min(a))

	// Lane-wise comparison yields a mask of all-ones or all-zeros per
	// lane; select picks from two vectors by that mask.
	mask := simd.lanes_gt(b, a)
	filtered := simd.select(mask, b, a)
	fmt.println("b > a mask:", mask)
	fmt.println("selected:", filtered)

	// A dot product in the shape a vectorised loop takes: multiply
	// lane-wise, then reduce once.
	dot := simd.reduce_add_ordered(a * b)
	fmt.println("dot:", dot)

	// The lane count is part of the type and fixed at compile time;
	// how the target maps it to registers is up to the backend.
	fmt.println("lanes:", len(a), "| bytes:", size_of(a))
}
