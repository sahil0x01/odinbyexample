---
title: For
slug: for
chapter: control-flow
order: 3
run: odin run for.odin -file
gotcha: "`for i in 0..<n` yields the element and then the index, so `for i, j in 0..<3` gives `i` the range value and `j` the counter; the loop variable is a copy, and assigning to it does not change the collection."
glossary: [range-operator]
related: [range-iteration, switch]
odin: dev-2026-12
---

Odin has one loop keyword. `for` covers the C-style three-clause loop, `while`-style loops, and iteration over a range, an array, a slice, a string or a map. This program shows the forms that do not iterate over a collection; the next example covers the ones that do.

<!-- code: for.odin -->
<!-- output: output.txt -->

The three-clause form runs the initializer once, tests the condition before every iteration, and runs the post statement after each one. `i += 1` is the only increment syntax; there is no `++`.

`0..<3` and `1..=3` are range values, and `for i in range` walks them in order. Ranges appear elsewhere too, as `case 9..=17` in a switch and as array literal fields. `for n < 100` has no initializer or post statement and loops while the condition holds; `for {}` with nothing at all loops until a `break`.

`break` and `continue` behave as in C and always apply to the innermost loop. Odin has no labelled `break`, so leaving an outer loop from an inner one takes a flag variable or a procedure with an early `return`.
