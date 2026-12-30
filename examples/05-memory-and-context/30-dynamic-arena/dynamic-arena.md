---
title: Dynamic arenas
slug: dynamic-arena
chapter: memory-and-context
order: 3
run: odin run dynamic-arena.odin -file
gotcha: "`mem.Dynamic_Arena` must be initialised with `mem.dynamic_arena_init` before its first allocation (the allocator panics with 'You must call dynamic_arena_init on a Dynamic Arena before using it'), and `mem.dynamic_arena_destroy` is the only call that frees the blocks — `dynamic_arena_reset` keeps them for reuse."
glossary: [arena, allocator]
related: [fixed-arena, the-context]
odin: dev-2026-12
---

A dynamic arena gives you the bump-allocation behaviour of a fixed arena without a buffer you sized in advance. It asks a backing allocator for blocks as they are needed, hands out slices of them in order, and never frees one object at a time. Use it when you know a phase's allocations all die together but not how much memory the phase needs.

<!-- code: dynamic-arena.odin -->
<!-- output: output.txt -->

`mem.dynamic_arena_init(&arena)` uses `context.allocator` for both the block allocator and the small arrays that track blocks, so call it before you swap `context.allocator` for the arena itself. The defaults matter: blocks are 64 KiB, and any single allocation of 6400 bytes or more is *out-of-band*, meaning it gets a block of its own rather than being carved from the current one. Twenty 4 KiB allocations therefore fill and retire one block (`retired blocks: 1`), while one 100 KiB allocation lands in `out_band_allocations`.

`mem.dynamic_arena_reset` ends every allocation but keeps the blocks on an unused list, so the next `make` reuses one instead of calling the heap; that is the call to use between frames or requests. `mem.dynamic_arena_destroy` is the one that frees every block, including the unused ones, and the arena is unusable afterwards. A `defer mem.dynamic_arena_destroy(&arena)` next to the initialisation is the habit to form.

Pointers into the arena stay valid until the reset or destroy, exactly as with a fixed arena. `context.allocator = mem.dynamic_arena_allocator(&arena)` and restoring it on the way out makes every allocating call inside the scope come from the arena without changing a single signature.
