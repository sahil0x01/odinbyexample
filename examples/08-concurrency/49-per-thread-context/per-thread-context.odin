package main

import "base:runtime"
import "core:fmt"
import "core:math/rand"
import "core:mem"
import "core:thread"

// Each thread has its own context: its own allocator, temp allocator,
// random generator and logger. A new thread starts with the default
// context (the heap allocator and a default, entropy-seeded generator)
// regardless of what the thread that started it had installed.
Job :: struct {
	arena:            ^mem.Arena,
	seed:             u64,
	started_on_heap:  bool,
	roll:             int,
	arena_bytes_used: int,
}

worker :: proc(data: rawptr) {
	job := cast(^Job)data

	// The parent's context is not inherited: this thread begins on the heap.
	job.started_on_heap = context.allocator.procedure == runtime.heap_allocator().procedure

	// Install what the worker needs into its own context: an allocator
	// passed down in the data, and its own seeded generator.
	context.allocator = mem.arena_allocator(job.arena)
	rand.reset(job.seed)
	job.roll = rand.int_max(6) + 1

	p := new(int)
	p^ = 11
	job.arena_bytes_used = job.arena.offset
	// The thread's own context is the only one changed; main's is not.
}

main :: proc() {
	buffer: [1024]u8
	arena: mem.Arena
	mem.arena_init(&arena, buffer[:])

	// main installs the arena and seeds its own generator.
	previous := context.allocator
	defer context.allocator = previous
	context.allocator = mem.arena_allocator(&arena)
	rand.reset(7)
	main_roll := rand.int_max(6) + 1

	job := Job{arena = &arena, seed = 7}
	t := thread.create_and_start_with_data(&job, worker)
	assert(t != nil)
	thread.join(t)
	thread.destroy(t)

	fmt.println("worker started on the heap allocator:", job.started_on_heap)
	fmt.println("worker roll:", job.roll, "| main roll with the same seed:", main_roll)
	fmt.println("arena bytes the worker allocated:", job.arena_bytes_used)
}
