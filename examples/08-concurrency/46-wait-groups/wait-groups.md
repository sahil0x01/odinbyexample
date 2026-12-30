---
title: Wait groups
slug: wait-groups
chapter: concurrency
order: 2
run: odin run wait-groups.odin -file
gotcha: "A `Wait_Group`'s zero value is ready to use, but every `wait_group_add` must be matched by exactly one `wait_group_done`: a missing `Done` hangs `wait_group_wait` forever, and calling `Done` more times than `Add` panics with `sync.Wait_Group negative counter`."
glossary: [wait-group, concurrency]
related: [threads, mutexes-and-atomics]
odin: dev-2026-12
---

A wait group is a counter with a blocking read: add the number of pieces of work before starting them, have each worker decrement when it finishes, and wait until the counter reaches zero. `sync.Wait_Group` is the simplest way to fan work out to several threads and wait for all of it without keeping a `^Thread` per worker.

<!-- code: wait-groups.odin -->
<!-- output: output.txt -->

`sync.wait_group_add(&state.wg, len(tasks))` publishes the number of workers before any of them starts, so a fast worker that calls `wait_group_done` early cannot drive the counter to zero and let `wait` return before the slow ones have started. Each `compute` writes its own slot in `state.values` (disjoint indices, so no lock is needed) and then calls `sync.wait_group_done`.

`sync.wait_group_wait(&state.wg)` blocks until the counter reaches zero. At that point every write to `state.values` happened-before the wait returned, so reading the slice is safe, and the output order is fixed because the values are printed by index, not by the workers.

The threads are still joined afterwards in this example. `wait_group_wait` says the work is done, but the `^Thread` objects still need `thread.join` to reap the OS thread and `thread.destroy` to free the object. Using a wait group does not remove that duty; it removes the need to join *before* reading results.
