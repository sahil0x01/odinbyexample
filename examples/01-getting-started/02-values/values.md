---
title: Values
slug: values
chapter: getting-started
order: 2
run: odin run values.odin -file
gotcha: "A literal such as 1.0 is an untyped f64 and adapts to the other operand, so `f32(1) * 1.0` compiles and `x := 1.0` makes an f64; it is mixing two *typed* values that fails, with `Mismatched types in binary expression: 'f32' vs 'f64'`."
glossary: [untyped-constant, f64]
related: [variables, integers-and-floats]
odin: dev-2026-12
---

Odin literals are untyped until something forces a type on them. This program shows the two defaults you will meet most often, how to pick a type yourself, and how an untyped constant keeps full precision until it is used.

<!-- code: values.odin -->
<!-- output: output.txt -->

`:=` infers the type from the value. An integer literal becomes `int`, which is pointer-sized (64 bits on every platform this site runs on), and a literal containing a decimal point becomes `f64`. `type_of` returns the `typeid` of a value's static type, which is a quick way to check an inference in a scratch program.

Writing `name: T = value` overrides the default, and `T(value)` converts a value that already has a type, truncating when going from float to int. The constant `big` is untyped, so `1 << 40` is an exact 64-bit integer in one `println` and a rounded single-precision float in the next; the same expression written as `x := 1 << 40` would have fixed `x` as an `int` from then on. `size_of` reports the byte width of a type at compile time.
