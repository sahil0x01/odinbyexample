---
title: Per-thread context
slug: per-thread-context
chapter: concurrency
order: 5
run: odin run per-thread-context.odin -file
gotcha: "A new thread does not inherit the parent's context: it starts on the heap allocator with a default, entropy-seeded random generator even if `main` seeded `rand` and swapped `context.allocator`, so a worker must install (or be passed) its own allocator and call `rand.reset` itself."
glossary: [context, thread]
related: [the-context, threads]
odin: dev-2026-12
---

Every thread has its own `context` value, and the random generator's state is part of it. A worker therefore starts with the heap allocator and a generator that has not been seeded by you, no matter what the thread that started it did. This program shows the worker checking that, installing an allocator that was passed down in its data, and seeding its own generator so both threads roll the same number.

<!-- code: per-thread-context.odin -->
<!-- output: output.txt -->

The worker's first line compares `context.allocator.procedure` with the heap allocator's: it is `true`, because a new thread gets `runtime.default_context()`, not a copy of `main`'s context. `main` had swapped in the arena and seeded `rand` with 7 before starting the thread, and none of that reached the worker. `rand.reset(7)` in `main` only resets the calling thread's thread-local generator state; each thread that wants deterministic random numbers must reset its own.

The worker gets what it needs through the data pointer: `job.arena` is the allocator to install, and `job.seed` is the seed to reset with. `context.allocator = mem.arena_allocator(job.arena)` affects this thread only, so `new(int)` now comes from the arena (296 bytes used, including the dynamic bookkeeping the arena allocator does on first use) and `main`'s context still points where it did. Both threads rolling `int_max(6) + 1` after `reset(7)` produce 3, which is the check that the seeds took.

When you spawn with `thread.create_and_start_with_data(data, fn, context)` and pass `main`'s context as the third argument, the worker starts with that context instead, including its allocator. Even then the generator state is a per-thread copy, so seeding stays a per-thread job. Passing the context is convenient for allocators and loggers; explicit fields in the data struct are easier to read and do not accidentally share a temp allocator.
