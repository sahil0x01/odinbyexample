package main

import "core:fmt"
import "core:sync/chan"
import "core:thread"

// A channel is a typed pipe between threads. Buffered, so sending
// does not wait while the buffer has room.
Jobs :: struct {
	jobs: ^chan.Chan(int),
	done: ^chan.Chan(int),
}

producer :: proc(data: rawptr) {
	ch := cast(^Jobs)data
	for i in 1..=5 {
		// send blocks only when the buffer is full.
		chan.send(ch.jobs^, i)
	}
	// close marks that no more values will be sent.
	chan.close(ch.jobs)
}

consumer :: proc(data: rawptr) {
	ch := cast(^Jobs)data
	total := 0
	for {
		// recv returns (value, ok); ok is false after close and drain.
		value, ok := chan.recv(ch.jobs^)
		if !ok {
			break
		}
		total += value
	}
	chan.send(ch.done^, total)
}
main :: proc() {
	jobs, jerr := chan.create_buffered(chan.Chan(int), 4, context.allocator)
	assert(jerr == nil)
	defer chan.destroy(jobs)
	done, derr := chan.create_buffered(chan.Chan(int), 1, context.allocator)
	assert(derr == nil)
	defer chan.destroy(done)

	shared := Jobs{jobs = &jobs, done = &done}
	p := thread.create_and_start_with_data(&shared, producer)
	c := thread.create_and_start_with_data(&shared, consumer)

	total, ok := chan.recv(done)
	fmt.println("sum from the consumer:", total, ok)
	thread.join(p)
	thread.join(c)
	thread.destroy(p)
	thread.destroy(c)

	// The consumer drained the channel after it was closed, so the
	// next receive reports false; is_closed confirms the state.
	_, ok = chan.recv(jobs)
	fmt.println("recv on drained channel:", ok, "| closed:", chan.is_closed(&jobs))
}
