---
title: Range iteration
slug: range-iteration
chapter: control-flow
order: 4
run: odin run range-iteration.odin -file
gotcha: "`for v, i in` yields the element first and the index second, the opposite of Go's `for i, v := range`, and the element is a copy: assign to it through `for &v in` or you are editing a throwaway."
glossary: [range-iteration, soa]
related: [for, soa-arrays]
odin: dev-2026-12
---

`for ... in` walks any collection Odin knows about: fixed arrays, slices, dynamic arrays, strings, bit sets and `#soa` arrays. The loop variable can be a copy of each element or a pointer to it, and that choice is the one that matters in practice.

<!-- code: range-iteration.odin -->
<!-- output: output.txt -->

`for score, i in scores` binds the element to `score` and the position to `i`. The order is element then index, which is the reverse of Go and a common source of swapped output. Drop either with `_`.

`for &score in scores` binds `score` as `^int`, a pointer to the current element, so `score += 5` edits the array itself. Without the `&`, the loop variable is a copy and assignments to it are discarded when the iteration ends.

Strings yield a `rune` and the byte offset of that rune, not a rune count, so a multi-byte character makes the index jump. `#soa[]Vec2` iterates like an array of `Vec2` even though the memory is laid out by field; chapter 5 shows why you would want that. Maps are the one collection this example leaves out, because their iteration order is random; the maps example sorts the keys first.
