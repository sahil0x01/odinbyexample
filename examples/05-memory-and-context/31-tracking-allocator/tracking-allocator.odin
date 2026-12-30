package main

import "core:fmt"
import "core:mem"

main :: proc() {
	// The tracking allocator wraps a real one and records every
	// allocation: counts, live bytes, peak.
	backing := context.allocator
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, backing)
	defer mem.tracking_allocator_destroy(&track)

	// The default bad-free callback panics. This one records the
	// offending pointer and location so a test can assert on them.
	track.bad_free_callback = mem.tracking_allocator_bad_free_callback_add_to_array

	previous := context.allocator
	defer context.allocator = previous
	context.allocator = mem.tracking_allocator(&track)

	a := make([]int, 1000)      // 8000 bytes, kept
	b := make([dynamic]int, 16) // grows as we append
	for i in 0..<16 {
		append(&b, i)
	}
	fmt.println("allocations:", track.total_allocation_count, "| live bytes:", track.current_memory_allocated)
	fmt.println("peak:", track.peak_memory_allocated, "| a[0]:", a[0], "| len(b):", len(b))

	// Freeing updates the counters.
	delete(a)
	fmt.println("after delete(a): live", track.current_memory_allocated, "| frees:", track.total_free_count)

	// append reallocates: the tracking allocator sees a free of the old
	// buffer and an allocation of the new one, which is why the count
	// is higher than the two explicit objects.
	delete(b)
	fmt.println("after delete(b): live", track.current_memory_allocated, "| peak stays:", track.peak_memory_allocated)

	// A double free is caught rather than passed on to the heap.
	p := new(int)
	free(p)
	free(p)
	fmt.println("bad frees recorded:", len(track.bad_free_array), "| at line:", track.bad_free_array[0].location.line)

	// Anything still live at the end of the scope is a leak; these
	// counters are how tests catch one.
	if track.current_memory_allocated != 0 {
		fmt.println("leaked", track.current_memory_allocated, "bytes!")
	}
}
