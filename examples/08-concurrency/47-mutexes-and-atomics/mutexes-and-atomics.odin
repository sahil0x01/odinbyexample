package main

import "core:fmt"
import "core:sync"
import "core:thread"

// A mutex guards a value several threads update. Lock, read and write,
// unlock: nothing else runs between lock and unlock.
Shared :: struct {
	mu:           sync.Mutex,
	mutex_total:  int,
	atomic_total: int,
	claim:        int,
	claims:       int,
}

Worker_Data :: struct {
	shared: ^Shared,
	id:     int,
}

worker :: proc(data: rawptr) {
	wd := cast(^Worker_Data)data
	s := wd.shared
	for _ in 0..<10_000 {
		// The mutex makes the read-modify-write one step.
		sync.mutex_lock(&s.mu)
		s.mutex_total += 1
		sync.mutex_unlock(&s.mu)

		// The atomic version needs no lock: one instruction adds and
		// returns the previous value.
		sync.atomic_add(&s.atomic_total, 1)
	}

	// Claim a one-time slot: only the worker that finds 0 swaps in its
	// own id. compare_exchange returns the old value, so 0 means won.
	if sync.atomic_compare_exchange_strong(&s.claim, 0, wd.id) == 0 {
		sync.atomic_add(&s.claims, 1)
	}
}

main :: proc() {
	shared: Shared
	workers: [4]Worker_Data
	threads: [4]^thread.Thread
	for i in 0..<len(threads) {
		workers[i] = Worker_Data{shared = &shared, id = i + 1}
		t := thread.create_and_start_with_data(&workers[i], worker)
		assert(t != nil)
		threads[i] = t
	}
	for t in threads {
		thread.join(t)
		thread.destroy(t)
	}
	fmt.println("mutex total:", shared.mutex_total, "| atomic total:", shared.atomic_total)
	fmt.println("claim taken:", shared.claim != 0, "| number of claimers:", shared.claims)
}
