---
title: Slices
slug: slices
chapter: basic-types
order: 5
run: odin run slices.odin -file
gotcha: "A slice has `len` but no `cap`, and slicing past it traps at runtime with `Bounds check failed: 5 is out of range 0..<3`; `-no-bounds-check` removes the trap and turns the same code into a read of unrelated memory."
glossary: [slice, bounds-check]
related: [arrays, dynamic-arrays]
odin: dev-2026-12
---

A slice `[]T` is a pointer to elements plus a length. It is the view you pass to procedures that should work on an array, a dynamic array, or part of either. This program shows sharing memory, making a slice you own, copying into one, and what a bounds failure looks like.

<!-- code: slices.odin -->
<!-- output: output.txt -->

`numbers[1:4]` does not copy. `s` points at `numbers[1]` and is three elements long, so `s[0] = 20` shows up in `numbers`, and `raw_data(s) == &numbers[1]` is true. The lower bound is inclusive and the upper is exclusive; either may be omitted (`numbers[:2]`, `numbers[2:]`).

`make([]int, 3)` is different: it asks `context.allocator` for memory that belongs to the slice alone, zero-filled, and it is yours to `delete`. A slice parameter in a procedure is a view; assigning to `s[i]` changes what it views, but `append` cannot grow it. Growing is the dynamic array's job.

`copy(dst, s)` copies `min(len(dst), len(s))` elements and returns that count, so a two-element `dst` receives two elements even though `s` has three. Reading or slicing outside the length panics with a message naming the index and the range; that check is on by default and removed with `-no-bounds-check`, which is a trade you make with evidence, not by habit.
