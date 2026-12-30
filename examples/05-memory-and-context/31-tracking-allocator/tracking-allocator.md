---
title: Tracking allocator
slug: tracking-allocator
chapter: memory-and-context
order: 4
run: odin run tracking-allocator.odin -file
gotcha: "`mem.tracking_allocator_init` installs a bad-free callback that panics by default (`Tracking allocator error: Bad free of pointer ...`); assign `mem.tracking_allocator_bad_free_callback_add_to_array` if you would rather collect bad frees and assert on them, and remember to call `mem.tracking_allocator_destroy`."
glossary: [tracking-allocator, memory-leak]
related: [the-context, testing]
odin: dev-2026-12
---

A tracking allocator wraps another allocator and records every allocation and free it sees. It counts calls and bytes, tracks each live allocation with the place it was made, and reports a double or invalid free. It is the tool for answering "is this code leaking, and where" without a profiler.

<!-- code: tracking-allocator.odin -->
<!-- output: output.txt -->

`mem.tracking_allocator_init(&track, backing)` takes the allocator to forward to, and `mem.tracking_allocator(&track)` returns the wrapper to install as `context.allocator`. From then on, `total_allocation_count`, `current_memory_allocated`, `peak_memory_allocated`, `total_free_count` and the rest update on every call. The example allocates a 1000-element slice (8000 bytes) and a dynamic array that starts with room for 16 and is grown to 32 by the appends, which is why the counts do not match the number of variables: each `append` past capacity is a free of the old buffer plus a fresh allocation. That is the kind of hidden churn the tracker makes visible.

The bad-free callback is the other half. The default, `tracking_allocator_bad_free_callback_panic`, stops the program at the offending line; swapping it for `tracking_allocator_bad_free_callback_add_to_array` records the pointer and source location in `track.bad_free_array` so the example can print the line number and a test can assert on it. A double free of a `new(int)` pointer here is never passed through to the real heap.

Read the counters at the end of a scope: if `current_memory_allocated` is not back to its starting value, something is still live and the tracker's `allocation_map` knows the source location of each outstanding allocation. `mem.tracking_allocator_destroy` frees the bookkeeping itself, so it must run even when a leak is found.
