package main

import "core:fmt"
import "core:thread"

// A thread procedure has the fixed signature proc(rawptr). The rawptr
// is whatever data pointer was passed at the call site.
Job :: struct {
	id:     int,
	result: int,
}

worker :: proc(data: rawptr) {
	job := cast(^Job)data
	// Some work that would block or keep a core busy.
	total := 0
	for i in 0..<job.id * 1000 {
		total += i
	}
	job.result = total
}

main :: proc() {
	jobs := [4]Job{{id = 1}, {id = 2}, {id = 3}, {id = 4}}
	threads: [4]^thread.Thread

	for &job, i in jobs {
		t := thread.create_and_start_with_data(&job, worker)
		assert(t != nil)
		threads[i] = t
	}

	// join waits for each worker. The threads may finish in any order;
	// the result is read from the job structs, not printed by workers.
	for t in threads {
		thread.join(t)
		thread.destroy(t)
	}

	for job in jobs {
		fmt.println("job", job.id, "result", job.result)
	}
	fmt.println("all workers finished")
}
