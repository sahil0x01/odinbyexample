---
title: Multiple return values
slug: multiple-return-values
chapter: getting-started
order: 6
run: odin run multiple-return-values.odin -file
gotcha: "A two-value procedure cannot be used where one value is expected: `q := safe_divide(9, 4)` fails with `Assignment count mismatch '2' = '1'`; write `q, _ :=` or `if q, ok :=` instead."
glossary: [ok-pattern]
related: [procedures, or-return]
odin: dev-2026-12
---

Odin procedures can return several values, and the most common shape by far is a result followed by a `bool` saying whether the result is meaningful. This program shows the three ways of receiving such a pair.

<!-- code: multiple-return-values.odin -->
<!-- output: output.txt -->

`safe_divide` names its results, so both start at their zero values and the early `return` for a zero divisor needs no arguments: it hands back `0` and `false`. Assigning `ok = true` before the final `return` is the whole success path.

At the call site, `if q, ok := safe_divide(10, 2); ok` declares `q` and `ok` for the duration of the `if` statement and its branches, which keeps the check and the use together. When only the flag matters, `_` discards the value. The last call stores both results in ordinary variables. The same two-value pattern appears in `map` lookups, type assertions, channel receives and every allocator, so it is worth recognising on sight.
