---
title: Memory operations
slug: memory-operations
chapter: bits-bindings-and-images
order: 2
run: odin run memory-operations.odin -file
gotcha: "`mem.copy`, `mem.zero` and `mem.zero_slice` take a byte count, not an element count, so `mem.copy(raw_data(dst), raw_data(src), len(src))` on an `[]int` copies only a quarter of the data; multiply by `size_of(int)` as the example does."
glossary: [memory-operations, pointer]
related: [pointers, bit-manipulation]
odin: dev-2026-12
---

The built-in `copy`, `append` and `delete` cover typed slices and dynamic arrays. When what you hold is a raw pointer and a length — from a foreign function, a buffer, or an allocator — `core:mem` has the untyped versions: copy, zero, and the procedures that build slices and walk pointers without pointer arithmetic.

<!-- code: memory-operations.odin -->
<!-- output: output.txt -->

`mem.copy(raw_data(dst[:]), raw_data(src[:]), len(src) * size_of(int))` copies `n` bytes from one pointer to another. The count is bytes; passing the element count of an `[]int` would copy a quarter of the values. The copy is a straight move, not an overlapping one. `mem.zero(&dst[1], size_of(int) * 2)` clears two integers regardless of their type, and `mem.zero_slice(bytes[:3])` is the typed shorthand for a slice.

`mem.slice_ptr(&buf[0], 4)` turns a pointer and an element count into a `[]T` view. Since Odin has no arithmetic on `^T`, the way to reach the next element is `mem.ptr_offset(&buf[0], 4)`, which returns a pointer 4 elements further along; the example uses it to show the second half of the buffer as its own slice. Both slices share `buf`, which the printed values confirm.

`mem.new_clone(original)` makes an allocated copy of a value on an allocator (two results: the `^T` and an `Allocator_Error`), which is how you clone a struct into a long-lived allocator. `mem.make_slice([]int, 3, context.allocator)` is `make` spelled with a type argument rather than a generic parameter, useful when the element type is only known as a `typeid` at a call site. Every allocation is yours to `delete` or `free`.
