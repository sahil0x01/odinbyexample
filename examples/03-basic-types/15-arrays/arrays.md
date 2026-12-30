---
title: Arrays
slug: arrays
chapter: basic-types
order: 4
run: odin run arrays.odin -file
gotcha: "An array is a value: assigning `backup := fixed` or passing `fixed` to a procedure copies every element, so a procedure that should change the caller's array must take `^[N]T`; and `[3]int` and `[4]int` are different types, so there is no assigning one to the other."
glossary: [array]
related: [slices, dynamic-arrays]
odin: dev-2026-12
---

A fixed array is `[N]T`: its length is part of its type and is known at compile time. This program covers literals, zero values, value semantics, element-wise arithmetic, and turning an array into a slice.

<!-- code: arrays.odin -->
<!-- output: output.txt -->

`[5]int` holds exactly five integers inline, so `size_of(fixed)` is 40 on a 64-bit build. A literal can leave elements out (`[6]int{2 = 99, 5 = 7}` sets only those two) and the rest are zero. `len` is a compile-time constant for a fixed array, not a runtime lookup.

The line that matters is `backup := fixed`. Odin copies the whole array; editing `backup[0]` leaves `fixed[0]` alone. This is the opposite of a slice or a dynamic array, which share their backing store, and it is why fixed arrays are cheap for small data (a `[3]f32` passed to a procedure) and a mistake for large ones. Pass `^[N]T` when the procedure must mutate the caller's array.

Arrays of numbers support element-wise arithmetic (`a + b`, `a * 2`), and a fixed array of two to four numbers has swizzle fields `.x`, `.y`, `.z`, `.w`, which is where the `a.x` in the dot product comes from. Finally, `fixed[:]` turns the array into a slice that refers to its memory, and `fixed[1:3]` is a slice of a subrange; the slices example takes over from here.
