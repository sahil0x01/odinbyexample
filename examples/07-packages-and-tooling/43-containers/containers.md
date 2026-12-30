---
title: Containers
slug: containers
chapter: packages-and-tooling
order: 5
run: odin run containers.odin -file
gotcha: "`pool.put` zeroes the object before returning it to the free list and `pool.get` only adds to `num_outstanding` while the object is checked out, so a reused pointer comes back with every field reset; and `container/queue` is a ring buffer whose `len` is a procedure (`queue.len(q)`), not a built-in `len(q)`."
glossary: [container, ring-buffer]
related: [dynamic-arrays, custom-allocator]
odin: dev-2026-12
---

`core:container` holds the data structures that are not built into the language: a growable ring buffer, a binary heap, an object pool, an intrusive list, an LRU cache and a few trees. This program uses the three you are most likely to reach for first. All of them are value types that you initialise with an allocator and destroy when finished.

<!-- code: containers.odin -->
<!-- output: output.txt -->

`queue.Queue(int)` is a ring buffer: `init` takes a starting capacity and an allocator, `push_back` and `push_front` add, `pop_front` and `pop_back` remove and return, `front` and `back` peek. `queue.len(q)` and `queue.cap(q)` are procedures because the queue keeps its own length and offset into the backing slice. It grows when it fills, so the initial capacity is a hint, not a limit.

`priority_queue.Priority_Queue(int)` is a binary heap. `init` needs a `less` procedure that says whether one element should come out before another, and a `swap`; `priority_queue.default_swap_proc(int)` supplies the swap. With `a < b` the queue is a min-heap, so the pops come out 10, 20, 30. Push and pop are O(log n), and peeking is `priority_queue.peek`.

`pool.Pool(Node)` hands out `^Node` pointers, reusing the memory of objects you `put` back. The element type needs one pointer field named in `pool.init(&p, "link")`. `num_outstanding` counts objects checked out and `num_ready` counts those on the free list. Putting an object zeroes it, so the second `get` returns the same pointer with `value` reset to 0: treat `put` as giving the object up. The pool never frees individual elements; `destroy` releases its blocks.
