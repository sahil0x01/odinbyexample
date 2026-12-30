---
title: Constants
slug: constants
chapter: getting-started
order: 4
run: odin run constants.odin -file
gotcha: "A typed constant such as `TAX_RATE : f32 : 0.1` is an f32 everywhere, so `price * TAX_RATE` with an f64 `price` is a type error; leave constants untyped unless you specifically want to pin their type."
glossary: [untyped-constant]
related: [values, enumerations]
odin: dev-2026-12
---

`::` binds a name once. Used on a literal or an expression it makes a constant, which in Odin can be untyped (it becomes whatever type the surrounding expression needs) or typed (it has one type forever). Strings, arrays and other compound values can be constants as well, and they are read-only.

<!-- code: constants.odin -->
<!-- output: output.txt -->

`TAU` is untyped, so the same constant is an `f32` in the first `printf` and an `f64` in the second without any conversion. `TAX_RATE` has a type, so it stays an `f32` even in `f64` arithmetic; multiplying it by an `f64` requires `f64(TAX_RATE)`. Notice the printed tax: widening the `f32` nearest to 0.1 exposes that it is really about 0.1000000015, which is the kind of surprise a typed float constant invites.

`WEEKDAYS` and `GREETING` show compound constants. They behave like values of their type: you can index, slice, take `len`, and concatenate, but `WEEKDAYS[0] = "monday"` is a compile error. Use a constant for anything that is fixed at compile time; it costs nothing at runtime and documents that the value never changes.
