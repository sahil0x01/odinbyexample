package main

import "core:fmt"
import "core:mem"

main :: proc() {
	// A dynamic arena fetches blocks from a backing allocator (the heap
	// by default) and hands them out in order, like a fixed arena that
	// grows a block at a time.
	arena: mem.Dynamic_Arena
	mem.dynamic_arena_init(&arena)
	defer mem.dynamic_arena_destroy(&arena)

	previous := context.allocator
	defer context.allocator = previous
	context.allocator = mem.dynamic_arena_allocator(&arena)

	// In-band allocations (below the out-of-band threshold of 6400
	// bytes) come from the current 64 KiB block. Enough of them retire
	// that block and start a second one.
	chunks: [20][]u8
	for i in 0..<len(chunks) {
		chunks[i] = make([]u8, 4096)
	}
	fmt.println("20 chunks of", len(chunks[0]), "bytes | retired blocks:", len(arena.used_blocks))

	// One large allocation is out-of-band: a block sized for it alone.
	out := make([]u8, 100 * 1024)
	out[0] = 3
	fmt.println("out-of-band bytes:", len(out), "| out-of-band allocations:", len(arena.out_band_allocations))

	// reset ends every allocation but keeps the blocks for reuse.
	mem.dynamic_arena_reset(&arena)
	fmt.println("after reset: retired", len(arena.used_blocks), "unused", len(arena.unused_blocks), "out-of-band", len(arena.out_band_allocations))

	// The next allocation takes a block from the unused list instead of
	// asking the heap again.
	again := make([]u8, 16)
	fmt.println("reused a block for:", len(again), "| unused now:", len(arena.unused_blocks))

	// dynamic_arena_destroy, deferred above, is what hands the blocks
	// back to the heap.
	_ = again
}
