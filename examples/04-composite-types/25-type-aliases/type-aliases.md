---
title: Type aliases
slug: type-aliases
chapter: composite-types
order: 6
run: odin run type-aliases.odin -file
gotcha: "An alias is not a new type: `Meters :: f64` makes `Meters` and `f64` interchangeable, so an alias gives no unit safety; when you want the compiler to keep two things apart, `distinct` is the keyword you are looking for."
glossary: [type-alias, distinct-type]
related: [distinct-types, structs]
odin: dev-2026-12
---

`Name :: Type` where `Type` already exists is a type alias. It introduces a second name for the same type, which is useful for long generic instantiations, callback signatures, and domain vocabulary. It does not create a distinct type; for that there is `distinct`.

<!-- code: type-aliases.odin -->
<!-- output: output.txt -->

`Meters :: f64` and `f64` are identical to the compiler: `distance + plain` mixes them, `show_f64(distance)` accepts a `Meters`, and `size_of(Meters)` is 8. If you need "this float is meters and nothing else", `Meters :: distinct f64` from the previous example is the tool; the alias is for readability.

The example aliases a struct (`Vec :: Point`), and they are the same type: a `Vec` value assigns to a `Point` variable and `type_of` agrees. `Int_Table :: map[string]int` gives a readable name to a generic instantiation, which is the most common reason to write an alias in application code. `Callback :: proc(int) -> int` names a procedure signature so fields and parameters do not repeat it.

Use an alias when the new name makes a signature easier to read; use `distinct` when you need the compiler to stop you mixing two values up. An alias adds nothing at runtime.
