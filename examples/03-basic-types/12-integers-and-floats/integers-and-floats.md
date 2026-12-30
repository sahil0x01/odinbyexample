---
title: Integers and floats
slug: integers-and-floats
chapter: basic-types
order: 1
run: odin run integers-and-floats.odin -file
gotcha: "Integer overflow wraps silently in every build mode: a `u8` holding 250 plus 10 is 4, with no panic and no warning; and mixing two typed numeric values of different types or sizes is a compile error, not a promotion."
glossary: [integer-width, f32]
related: [values, booleans]
odin: dev-2026-12
---

Odin's numeric types have explicit widths: `i8` through `i128`, `u8` through `u128`, `int` and `uint` (pointer-sized), and `f16`, `f32`, `f64`. This program shows how the fixed widths behave at their limits, how division rounds, why `f32` and `f64` disagree, and how arithmetic across types is checked.

<!-- code: integers-and-floats.odin -->
<!-- output: output.txt -->

A fixed-width integer holds exactly its range, and adding past the top wraps to the bottom with no check. `tiny` is a `u8`, so `250 + 10` prints `4`. If you need saturation, `clamp` or a wider type; if you need to know, check before adding. `max(u8)` is a compile-time constant, and `min`, `max`, `abs` and `clamp` are built-ins that work on any numeric type.

Integer division truncates toward zero and the remainder follows the dividend, so `-7 / 2` is `-3` and `-7 % 2` is `-1`. Floating point has the usual IEEE behaviour; the example prints `1.0 / 3.0` at full precision to show where `f32` runs out of digits.

Odin does not promote between numeric types. `f32(i) * scale` converts first; without the conversion the compiler rejects the mix. Integer literals are untyped and take on whatever type the other operand has, which is why `tiny += 10` compiles at all.
