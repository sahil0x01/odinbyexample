---
title: Custom allocators
slug: custom-allocator
chapter: memory-and-context
order: 5
run: odin run custom-allocator.odin -file
gotcha: "An `Allocator_Proc` must return `(nil, .Out_Of_Memory)` rather than a short slice when it cannot satisfy a request, and must handle every `Allocator_Mode`: returning `.Mode_Not_Implemented` for `.Free_All` makes `free_all(context.allocator)` fail with that error instead of rewinding."
glossary: [allocator, allocator-proc]
related: [tracking-allocator, the-context]
odin: dev-2026-12
---

Every allocator you have used so far — the heap, the arena, the tracking allocator — is a `runtime.Allocator`: a data pointer plus a procedure with the `runtime.Allocator_Proc` signature. Writing one yourself takes a switch over `Allocator_Mode` and is the best way to see what `make`, `append` and `free` actually ask for. This program implements a bump allocator over a fixed buffer.

<!-- code: custom-allocator.odin -->
<!-- output: output.txt -->

`bump_proc` receives the data pointer, which is `^Bump`, the mode, the requested `size` and `alignment`, and for frees or resizes the old pointer and size. `.Alloc` aligns the current offset up, checks the buffer has room, advances the offset, and returns a slice of the buffer. Returning `nil, .Out_Of_Memory` is how it refuses; the caller (`make`, here) turns that into a zero-length result. `.Free` and `.Free_All` rewind the offset to zero, because a linear allocator cannot free one object. `.Resize` returns the same block when it shrinks and refuses growth. `.Query_Features` and `.Query_Info` are optional and `Mode_Not_Implemented` is an acceptable answer to them.

`runtime.Allocator{procedure = bump_proc, data = b}` is the struct; assigning it to `context.allocator` is all it takes for the rest of the program to use it. `make([]int, 4)` asked for 32 bytes with 8-byte alignment, so the offset is 32. The failed 1000-byte allocation returns nothing and the program keeps running, which is the contract callers rely on. `free_all(context.allocator)` calls your procedure with `.Free_All`, and the offset returns to zero.

Read the mode list in `base:runtime` once: `.Alloc`, `.Free`, `.Free_All`, `.Resize`, `.Query_Features`, `.Query_Info`, `.Alloc_Non_Zeroed`, `.Resize_Non_Zeroed`. The zeroed variants exist so an allocator that does not zero can still serve zeroed requests; the tracking allocator is a good next read for how a complete one is written.
