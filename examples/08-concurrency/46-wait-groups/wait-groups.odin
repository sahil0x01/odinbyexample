package main

import "core:fmt"
import "core:sync"
import "core:thread"

// A wait group counts outstanding pieces of work: Add before starting
// workers, Done when a worker finishes, Wait until the counter is 0.
State :: struct {
	wg:     sync.Wait_Group,
	values: [8]int,
}

// Task carries the shared state and the slot this worker owns.
Task :: struct {
	state: ^State,
	index: int,
}

compute :: proc(data: rawptr) {
	task := cast(^Task)data
	task.state.values[task.index] = task.index * task.index
	// One Done per Add.
	sync.wait_group_done(&task.state.wg)
}

main :: proc() {
	state: State
	tasks: [8]Task
	threads: [8]^thread.Thread

	sync.wait_group_add(&state.wg, len(tasks))
	for i in 0..<len(tasks) {
		tasks[i] = Task{state = &state, index = i}
		t := thread.create_and_start_with_data(&tasks[i], compute)
		assert(t != nil)
		threads[i] = t
	}

	// Wait blocks until every worker has called Done.
	sync.wait_group_wait(&state.wg)
	fmt.println("squares:", state.values[:])
	fmt.println("counter is zero:", state.wg.counter == 0)

	// Join is not needed for ordering here (Wait already saw every
	// Done) but it reaps the threads, and destroy frees them.
	for t in threads {
		thread.join(t)
		thread.destroy(t)
	}
}
