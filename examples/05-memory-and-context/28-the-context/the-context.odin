package main

import "base:runtime"
import "core:fmt"

main :: proc() {
	// Every procedure sees an implicit `context` value. Its most used
	// field is `allocator`: make, new, append and most stdlib calls
	// allocate from it without you naming an allocator.
	p := new(int)
	p^ = 1
	fmt.println("context.allocator made this:", p^)

	// context.temp_allocator is a scratch allocator. Free everything it
	// handed out with one free_all call.
	scratch := make([]int, 100, context.temp_allocator)
	scratch[0] = 42
	sc := fmt.tprintf("built in the temp allocator: %d", scratch[0])
	fmt.println(sc)
	free_all(context.temp_allocator)

	// Swap the allocator for a scope: everything inside allocates from
	// the replacement, and restoring the old value returns to normal.
	before := runtime.heap_allocator()
	old := context.allocator
	context.allocator = context.temp_allocator
	buf := make([]byte, 16)
	fmt.println("temp still holds the buffer:", len(buf))
	context.allocator = old

	// A procedure receives a copy of the context it was called with.
	// Changing context inside a procedure does not leak out of it.
	check_allocator :: proc() {
		context.allocator = context.temp_allocator
		_ = make([]int, 1)
	}
	check_allocator()
	fmt.println("main still uses the heap:", context.allocator == before)
}
