package main

import "base:runtime"
import "core:fmt"

// A fallible allocator procedure returns (T, runtime.Allocator_Error),
// where .None means success. The trailing tag lets callers that do not
// care about the error drop it with a single assignment.
make_filled :: proc(n: int, value: int, allocator := context.allocator) -> ([]int, runtime.Allocator_Error) #optional_allocator_error {
	result := make([]int, n, allocator)
	for i in 0..<n {
		result[i] = value
	}
	return result, .None
}

// The error is the trailing result, so or_return propagates it and the
// caller's signature must end in the same type.
copy_twice :: proc(n: int) -> (out: []int, err: runtime.Allocator_Error) {
	first := make_filled(n, 1) or_return
	defer delete(first)

	second := make_filled(n, 2) or_return
	defer delete(second)

	out = make([]int, n * 2)
	copy(out[:n], first)
	copy(out[n:], second)
	return out, .None
}

main :: proc() {
	// callers that cannot fail on allocation can drop the error: the
	// trailing tag makes the single-value assignment legal.
	hopefully := make_filled(3, 7)
	fmt.println(hopefully, "| the error was dropped")
	delete(hopefully)

	values, err := make_filled(3, 7)
	fmt.println(values, "| error:", err)
	delete(values)

	both, err2 := copy_twice(3)
	defer delete(both)
	fmt.println("both:", both, "| error:", err2)

	// Handling a failure explicitly: check against .None and fall back.
	buf, alloc_err := make_filled(2, 9, context.allocator)
	if alloc_err != .None {
		fmt.println("allocation failed:", alloc_err)
	}
	defer delete(buf)
	fmt.println("buffer:", buf)
}
