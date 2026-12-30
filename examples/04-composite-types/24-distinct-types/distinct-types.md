---
title: Distinct types
slug: distinct-types
chapter: composite-types
order: 5
run: odin run distinct-types.odin -file
gotcha: "A distinct type never converts implicitly to or from its base type: `Meters(10) + 1.0` and passing a `Meters` to a procedure expecting `f64` both fail to compile; `f64(m)` and `Meters(x)` are the only doors, which is exactly what you want for units and IDs."
glossary: [distinct-type, type-safety]
related: [type-aliases, structs]
odin: dev-2026-12
---

`distinct` defines a new type with the same representation as an existing one but a separate identity. `Meters :: distinct f64` is laid out like an `f64` and shares nothing else with it: no arithmetic with plain floats, no passing to procedures that take `f64`, no mixing with `Feet`. This program shows the conversions that are required and why the restriction earns its keep.

<!-- code: distinct-types.odin -->
<!-- output: output.txt -->

`to_feet` takes a `Meters` and returns `Feet`, and inside it converts once: `Feet(f64(m) * 3.28084)`. Outside, `to_feet(distance)` is the only way to get feet from meters, and `f64(distance)` is the only way to get a plain number back. Trying to add a `Meters` to an `f64` literal is a type error, as is comparing a `Feet` with a `Meters`. The conversion is always written out, so a unit bug is a compile error rather than a Mars lander.

The same trick works for any base type. `User_ID :: distinct int` means `add(a, b: User_ID)` cannot be handed a `Database_Row_ID`, and `Tag :: distinct []u8` is a byte slice with a name: `len` and slicing still work because the underlying type is a slice, and `tag_len` shows a procedure that adds meaning on top. A distinct type over a struct is the usual way to give a domain object its own procedures, since Odin has no methods attached to types.

The cost is zero: a distinct type with a base of `f64` is 8 bytes and the conversions are no-ops in generated code. `type_aliases` covers the other tool, `::` with an existing type name, which does **not** create a new type and is for giving a shorter or clearer name to one you already have.
