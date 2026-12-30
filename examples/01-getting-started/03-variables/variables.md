---
title: Variables
slug: variables
chapter: getting-started
order: 3
run: odin run variables.odin -file
gotcha: "`-vet` makes shadowing an error: declaring `price` inside a block when an outer `price` exists fails with `Declaration of 'price' shadows declaration at line N`, so idiomatic Odin never relies on it."
glossary: [zero-value, vet]
related: [values, constants]
odin: dev-2026-12
---

Odin has exactly two ways to introduce a variable: `:=`, which infers the type, and `name: Type`, which gives the zero value. Assignment uses `=` and never changes a variable's type. This program covers both and shows how blocks see the variables around them.

<!-- code: variables.odin -->
<!-- output: output.txt -->

Every variable is initialised; there is no such thing as an uninitialised Odin variable. `total`, `label` and `ready` are declared without a value and start at `0`, `""` and `false`. Pointers, slices, dynamic arrays and maps start at `nil` in the same way.

A block can assign to a variable declared in an enclosing block, which is what the inner block does to `price`. Declaring a *new* `price` in the inner block is also legal Odin, but the outer variable becomes invisible until the block ends, and the compiler's `-vet` flag reports it as an error. Build with `-vet` and you will never chase a bug caused by an accidental shadow.
