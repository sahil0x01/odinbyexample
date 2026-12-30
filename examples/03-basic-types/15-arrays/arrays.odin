package main

import "core:fmt"

Vec3 :: [3]f32

main :: proc() {
	// A fixed array's length is part of its type. [3]int and [4]int are
	// different types.
	fixed := [5]int{10, 20, 30, 40, 50}
	fmt.println("len:", len(fixed), "size in bytes:", size_of(fixed))
	fmt.println("first:", fixed[0], "last:", fixed[len(fixed) - 1])

	// Unspecified elements start at the zero value, and a compound
	// literal can index the ones it sets.
	sparse := [6]int{2 = 99, 5 = 7}
	fmt.println("sparse:", sparse)

	// Arrays are values. Assigning one copies every element, and a
	// procedure receives a copy unless you pass a pointer.
	backup := fixed
	backup[0] = -1
	fmt.println("original untouched:", fixed[0], "copy:", backup[0])

	// Element-wise arithmetic works on arrays of numbers.
	a := Vec3{1, 2, 3}
	b := Vec3{4, 5, 6}
	fmt.println("a + b =", a + b, "a * 2 =", a * 2, "dot:", a.x*b.x + a.y*b.y + a.z*b.z)

	// len is a compile-time constant for an array; a range loop is the
	// normal way to visit it.
	total := 0
	for v in fixed {
		total += v
	}
	fmt.println("sum:", total)

	// A slice expression on an array produces a slice; here is the
	// whole array as a slice, and a subrange.
	fmt.println("slice of array:", fixed[:], "range:", fixed[1:3])
}
