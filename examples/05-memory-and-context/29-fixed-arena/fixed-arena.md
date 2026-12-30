---
title: Fixed arenas
slug: fixed-arena
chapter: memory-and-context
order: 2
run: odin run fixed-arena.odin -file
gotcha: "`mem.Arena` panics with 'Allocation on uninitialized Arena allocator' unless you call `mem.arena_init` with a buffer first, and when the buffer fills up `make` and `new` fail quietly by returning an empty slice or nil rather than panicking."
glossary: [arena, context]
related: [dynamic-arena, the-context]
odin: dev-2026-12
---

A fixed arena wraps memory you already own, such as a stack buffer. Nothing is freed one item at a time; `free_all` rewinds the buffer to its start. This is the shape you want for a frame's, a request's, or a parse's temporary data.

<!-- code: fixed-arena.odin -->
<!-- output: output.txt -->

`mem.arena_init` hands the arena a `[]byte`. Every `make`, `append`, and `new` that runs while `context.allocator` is the arena allocator carves the next bytes out of that buffer. `arena.offset` is how much has been used; `peak_used` is the high-water mark. The sizes printed here add up to a few hundred bytes because the arena also stores the dynamic array's header and the string data; there is no per-allocation metadata to pay for.

`free_all` does not call the heap. It sets `offset` to zero, and every allocation from the arena is ended at once. The buffer is reusable immediately: the next `make` starts from the front, which is what the second `used` print shows. `delete` on an individual arena allocation is a no-op, because a linear allocator has nothing to free back to; that is a feature for temporary data and a trap for data whose lifetime is not scoped.

The failure mode is worth knowing. If an allocation does not fit, `make` returns a zero-length slice and `new` returns `nil`; nothing panics, so an arena that is slightly too small shows up as an empty result rather than a crash. Size the buffer from `peak_used` after a representative run, and give the arena a buffer before using it: an uninitialised `mem.Arena` panics on the first allocation.
