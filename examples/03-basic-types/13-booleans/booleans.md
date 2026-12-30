---
title: Booleans
slug: booleans
chapter: basic-types
order: 2
run: odin run booleans.odin -file
gotcha: "`b8` and `bool` are different types: `b8` cannot be passed where `bool` is expected, and an integer or pointer is never implicitly a condition, so there is no `if ptr {` in Odin, only `if ptr != nil {`."
glossary: [boolean, short-circuit]
related: [integers-and-floats, if-else]
odin: dev-2026-12
---

Conditions in Odin are `bool`s. The type comes in five sizes: `bool` for everyday logic, and `b8`, `b16`, `b32`, `b64` for data that is stored as bytes or words. This program covers both, short-circuit evaluation, and the one rule that surprises C programmers.

<!-- code: booleans.odin -->
<!-- output: output.txt -->

`bool` is what `if`, `for`, `switch`, `&&`, `||` and `!` operate on. `b8` and its wider siblings are distinct types: `flag: b8 = true` stores a boolean in one byte, and `flag` can be used as a condition by itself, but it is not a `bool`, and a procedure expecting `bool` will not take it. To convert, compare: `flag == true`, or `b8(ready)` in the other direction. The prints show the comparison and the size of each type.

`&&` and `||` stop as soon as the result is known, so the right-hand call in `false && check()` never runs. Odin has short-circuit assignment too: `x &&= y` assigns only when `x` is true, which is a compact way to guard a field update.

There is no truthiness. `if count {` and `if ptr {` are compile errors; write `count != 0` or `ptr != nil`. That is a feature: the condition says what it means, and a forgotten comparison is caught at compile time.
