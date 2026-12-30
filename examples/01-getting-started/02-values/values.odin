package main

import "core:fmt"

main :: proc() {
	// A literal on its own has no type. With := it becomes an int, the
	// platform-sized signed integer.
	count := 42
	fmt.println("count is an int:", type_of(count) == int)

	// A literal with a decimal point defaults to f64, even when its
	// fractional part is zero.
	ratio := 1.0
	fmt.println("ratio is an f64:", type_of(ratio) == f64)

	// Annotate the declaration to choose another type, and use a type
	// conversion to change a value you already have.
	single: f32 = 1.5
	fmt.println("f32 times two:", single * 2)
	rate := 3.99
	fmt.println("3.99 as an int:", int(rate))

	// Untyped constants keep exact integer arithmetic until they are
	// used, so this shift is exact as an int and rounded as an f32.
	big :: 1 << 40
	fmt.println("2^40 as int:", big, "as f32:", f32(big))

	fmt.println("bytes: int", size_of(int), "f32", size_of(f32), "f64", size_of(f64))
}
