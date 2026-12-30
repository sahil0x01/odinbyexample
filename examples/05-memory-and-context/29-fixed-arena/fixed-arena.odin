package main

import "core:fmt"
import "core:mem"

main :: proc() {
	// The arena's storage is a buffer you already own. Here it is on
	// the stack; it could be a slice from anywhere.
	storage: [256]byte
	arena: mem.Arena
	mem.arena_init(&arena, storage[:])

	// Install the arena for a scope.
	previous := context.allocator
	defer context.allocator = previous
	context.allocator = mem.arena_allocator(&arena)

	// Every allocation carves out the next bytes of the buffer. There
	// is no per-object header and no free.
	names := make([dynamic]string)
	append(&names, "ada", "grace", "linus")
	p := new(int)
	p^ = 7
	fmt.println("names:", names, "| p:", p^)
	fmt.println("used:", arena.offset, "bytes | peak:", arena.peak_used)

	// free_all does not call the heap. It sets the offset back to zero,
	// and every allocation is gone at once.
	free_all(context.allocator)
	fmt.println("after free_all, used:", arena.offset, "| peak:", arena.peak_used)

	// The arena is reusable: the next allocation starts at the front.
	again := make([]int, 4)
	fmt.println("reused from start:", len(again), "| used:", arena.offset)

	// Freeing something from an arena individually is a no-op; the
	// allocator only knows how to rewind.
	delete(again)
	fmt.println("after delete, used still:", arena.offset)
}
