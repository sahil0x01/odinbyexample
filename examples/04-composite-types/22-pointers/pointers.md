---
title: Pointers
slug: pointers
chapter: composite-types
order: 3
run: odin run pointers.odin -file
gotcha: "Odin has no pointer arithmetic: `p + 1` does not compile on a `^T`, and a pointer's zero value is `nil` whose use panics; raw address stepping is a separate type, the multi-pointer `[^]T`, and `ptr_offset` from `core:mem`."
glossary: [pointer, nil]
related: [structs, memory-operations]
odin: dev-2026-12
---

A pointer holds the address of another value. The type is `^T`, `&value` takes an address, and `ptr^` reads or writes what it points at. This program shows the three uses you meet everywhere: mutating a procedure's argument, reaching fields of a struct, and owning memory that came from `new`.

<!-- code: pointers.odin -->
<!-- output: output.txt -->

`&n` produces a `^int`, and `p^` is the `int` behind it, both for reading and on the left of `=`. The zero value of any pointer is `nil`, and reading or writing through `nil` is a runtime panic, so check before using a pointer that can be missing.

Pointers to structs use `.` directly: `pp.x` is `pp^.x`, and it also works on the left of an assignment, which is why `scale(pp, 2)` changes the caller's `Point` instead of a copy. That is the main reason to take a pointer parameter in Odin: value semantics are the default and `^T` opts out. Odin does not use `*` for pointers and does not allow the `->` field syntax that C uses; the dot handles both cases.

`new(Point)` allocates one zero-initialised `Point` from `context.allocator` and returns a `^Point`; `free(heap)` gives it back. A pointer to a local variable is valid only while that variable is alive, so never return `&local` from a procedure: use `new` for anything that must outlive the call.

Odin deliberately has no arithmetic on `^T`. If you need to walk raw memory, the multi-pointer `[^]T` is the type for that, and `ptr_offset` in `core:mem` computes an offset; the memory-operations example shows those.
