---
title: Parametric polymorphism
slug: parametric-polymorphism
chapter: composite-types
order: 8
run: odin run parametric-polymorphism.odin -file
gotcha: "A `$T` or `$N` is only known inside the declaration that introduces it: a type alias `Row :: [$N]f32` fails with `'$N' is not a type`, and a polymorphic parameter cannot be used directly in the return type. It must be inferred from a parameter, and written without `$` in results (`-> [N]int`)."
glossary: [parametric-polymorphism, type-parameter]
related: [procedure-values, distinct-types]
odin: dev-2026-12
---

Odin's generics are explicit parameters marked with `$`, inferred at each call, and checked by `where` clauses. There is no separate generics syntax: a polymorphic procedure is an ordinary procedure with a parameter whose type starts with `$`, and the compiler produces a separate instance for each type it is called with.

<!-- code: parametric-polymorphism.odin -->
<!-- output: output.txt -->

`first :: proc(values: []$T) -> T` infers `T` from the slice you pass: `[]int` gives `T = int`, `[]string` gives `T = string`, and both print through one definition. `largest` adds `where intrinsics.type_is_numeric(T)`, which is checked before instantiation; calling `largest` with `[]string` is a compile error at the call site, not a runtime one. `base:intrinsics` holds the predicate vocabulary (`type_is_integer`, `type_is_array`, `type_is_comparable` and others), and any compile-time boolean expression is allowed in a `where`.

Types can be polymorphic too. `Stack :: struct($T: typeid)` has one field of type `[dynamic]T`, and `Stack(int)` and `Stack(string)` are distinct types as far as the compiler is concerned. `push` is written once against `Stack($T)` and instantiated for each. `$N` works for compile-time integers: `duplicate` takes a fixed array of any length and returns a fixed array of the same length. `N` is in scope in the signature, but in the return type it is written without the `$`, which is the one spelling rule worth memorising.

At runtime there is nothing hidden: `typeid_of` turns a `typeid` (a runtime type handle) into a comparable number, which is how a polymorphic container can remember what it holds. `type_of(value)` gives the static type at compile time. Write generic code when the same algorithm genuinely applies to many types; when it only ever sees one, a concrete procedure is simpler to read.
