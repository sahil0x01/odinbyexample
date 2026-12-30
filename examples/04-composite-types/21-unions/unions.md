---
title: Unions
slug: unions
chapter: composite-types
order: 2
run: odin run unions.odin -file
gotcha: "A union without `#no_nil` has an extra nil state, so the default `union {int, f64}` is 24 bytes while `union #no_nil {int, [4]u8}` is 16; and asserting the wrong variant with `v.(T)` panics unless you use the two-value `i, ok := v.(T)` form."
glossary: [union, type-assertion]
related: [distinct-types, enumerations]
odin: dev-2026-12
---

A union is a type that holds one of a fixed list of variants at a time, and remembers which. Odin's unions are a cross between a C union and a tagged variant: the tag is there, but you reach the value with a type assertion or a type switch rather than a field name. This program shows both, the `#no_nil` tag, and the common pattern of a union over structs.

<!-- code: unions.odin -->
<!-- output: output.txt -->

`Value` can hold an `int`, an `f64`, or a `string`, one at a time. Assigning a value picks the variant; reading it back takes an assertion. `v.(int)` yields the `int` if that is what `v` currently holds and panics otherwise, so code that is not certain uses `i, ok := v.(int)` and checks `ok`. `switch _ in v` is the type switch: each `case` names a type and the body can assert that type safely.

The size print is the difference `#no_nil` makes. `Value` is 24 bytes: room for the largest variant (a 16-byte `string` header) plus an 8-byte tag, rounded up, with the "holds nothing" state encoded in the tag. `Strict` drops that state and is stored inline, so it is just the 16 bytes of its largest variant, and its zero value is the first variant rather than nil. `remaining: Value` prints `empty is nil: true`; there is no equivalent for `Strict`.

The shape pattern is how Odin models alternatives without inheritance. Each alternative is a struct, the union lists them, and a procedure takes the union and switches on it. Write `#partial switch` when you deliberately handle only some variants; without it the compiler demands every one, so adding a `Triangle` later tells you which `area`-like procedures need a new case. `type_of` on a union variable is always the union's own type; to ask what it is holding at runtime, assert or switch.
