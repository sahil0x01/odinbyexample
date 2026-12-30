---
title: "#simd vectors"
slug: simd-vectors
chapter: memory-and-context
order: 7
run: odin run simd-vectors.odin -file
gotcha: "A `#simd[N]T` value is not indexable: `a[0]` fails with `Cannot index 'a' of type '#simd[4]f32'` and the fix is `simd.extract(a, 0)` to read and `a = simd.replace(a, 0, v)` to write; and the mask from `simd.lanes_*` is all-ones per lane (`0` or `4294967295`), not `0`/`1`."
glossary: [simd, vectorisation]
related: [soa-arrays, bit-manipulation]
odin: dev-2026-12
---

`#simd[N]T` is a fixed-length vector of `N` lanes of `T` that the compiler maps onto the target's SIMD registers where it can. Arithmetic on two vectors is lane-wise and the standard operations live in `core:simd`. It is the explicit tool for loops the auto-vectoriser does not catch, and it pairs naturally with `#soa` data.

<!-- code: simd-vectors.odin -->
<!-- output: output.txt -->

`#simd[4]f32{1, 2, 3, 4}` is four 32-bit floats, 16 bytes in total. `a + b`, `a * 2` and `b - a` apply to all four lanes in one operation, and the printed `<11, 22, 33, 44>` is how `fmt` shows a vector. To touch one lane, use `simd.extract(a, i)` and `simd.replace(a, i, v)`; indexing syntax is deliberately not allowed on vectors.

The reduction procedures collapse lanes into one scalar: `reduce_add_ordered(a)` sums, `reduce_max` and `reduce_min` find extremes. `simd.lanes_gt(b, a)` compares lane by lane and produces a mask with all bits set where true and zero where false; `simd.select(mask, b, a)` then builds a vector choosing per lane, which is the branch-free way to write max or clamp. The example's dot product is the pattern to copy: multiply the vectors lane-wise once, then reduce once at the end instead of reducing inside the loop.

`len(a)` is the lane count and `size_of(a)` is the bytes; both are compile-time constants. How those lanes are actually executed (one 128-bit register, two 256-bit halves, or scalar code on a target without SIMD) is the backend's choice, so write the arithmetic you mean and measure with `-o:speed` rather than assuming a particular instruction.
