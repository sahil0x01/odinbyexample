---
title: Threads
slug: threads
chapter: concurrency
order: 1
run: odin run threads.odin -file
gotcha: "`thread.join` waits for a worker but does not free the thread object: without `thread.destroy(t)` after the join, a `Tracking_Allocator` reports 288 bytes still live per thread; and the data pointer you pass must stay valid until the worker finishes."
glossary: [thread, concurrency]
related: [wait-groups, per-thread-context]
odin: dev-2026-12
---

`core:thread` is the thin layer over the operating system's threads. `thread.create_and_start_with_data` starts a procedure on a new OS thread with one `rawptr` of context, and `thread.join` waits for it. This program runs four jobs in parallel and reads their results from the job structs, which keeps the output in a fixed order.

<!-- code: threads.odin -->
<!-- output: output.txt -->

The worker signature is fixed: `proc(data: rawptr)`. The example casts the pointer back to `^Job`, computes a result into `job.result`, and returns. Nothing is shared between workers except the `jobs` array, and each worker writes only its own element, so no locking is needed. Results are printed by `main` after the joins rather than by the workers, because the order in which threads reach a `println` is up to the scheduler.

`thread.create_and_start_with_data(&job, worker)` allocates a `^Thread` (from `context.allocator`) and returns it. `thread.join(t)` waits; `thread.destroy(t)` releases the object. Skipping the destroy leaks the 288 bytes the thread object occupies, which the testing example's memory tracker would catch. A pointer to an element of `jobs` stays valid for the whole program because the array lives in `main`'s stack frame until it returns; a pointer to a loop variable that changes each iteration would not.

The threads in this example start with a fresh default context: the heap allocator and the default random generator, not whatever `main` had installed. Passing a context explicitly is the subject of `per-thread-context`; synchronising work is `wait-groups` and the two examples after it.
