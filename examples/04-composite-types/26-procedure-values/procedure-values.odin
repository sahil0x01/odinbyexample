package main

import "core:fmt"

// A procedure type is written with #type proc(...). Values of this
// type are pointers to code; they can be called like any procedure.
Bin_Op :: #type proc(a, b: int) -> int

add :: proc(a, b: int) -> int { return a + b }
sub :: proc(a, b: int) -> int { return a - b }

// A procedure that takes a procedure: the callback.
apply :: proc(values: []int, fn: Bin_Op, seed: int) -> int {
	acc := seed
	for v in values {
		acc = fn(acc, v)
	}
	return acc
}

// Procedures can have default parameters.
greet :: proc(name: string, greeting := "hello") -> string {
	return fmt.tprintf("%s, %s", greeting, name)
}

main :: proc() {
	f: Bin_Op = add
	fmt.println("f(2, 3) =", f(2, 3))
	f = sub
	fmt.println("after reassign:", f(5, 2))

	// A table of procedures chosen by index or map key.
	ops := [?]Bin_Op{add, sub, add}
	for op, i in ops {
		fmt.println("op", i, "->", op(10, i))
	}

	// Pass a named procedure by name; there is no closure over locals.
	nums := []int{1, 2, 3, 4}
	fmt.println("sum:", apply(nums, add, 0), "| sub:", apply(nums, sub, 10))

	// Default parameters and procedure literals: a literal cannot see
	// local variables (Odin has no closures), only what is passed in.
	fmt.println(greet("Ada"), "|", greet("Ada", "hi"))

	// The zero value of a procedure value is nil; calling it panics.
	// Two non-nil procedure values are equal only when they refer to
	// the same code: f currently holds sub.
	missing: Bin_Op
	fmt.println("zero value is nil:", missing == nil, "| f is sub:", f == Bin_Op(sub), "| f == add:", f == Bin_Op(add))
}
