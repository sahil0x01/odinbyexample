---
title: Procedures as values
slug: procedure-values
chapter: composite-types
order: 7
run: odin run procedure-values.odin -file
gotcha: "Odin has no closures: a procedure literal cannot read the enclosing procedure's local variables (`Undeclared name`), so a callback gets its context through an extra parameter or a pointer, never by capturing it."
glossary: [procedure-value, callback]
related: [procedures, parametric-polymorphism]
odin: dev-2026-12
---

A procedure can be stored in a variable, put in a table, passed to another procedure, and returned, as long as its type matches `#type proc(...)`. This program defines a small procedure type, uses it for a callback and a dispatch table, and shows default parameters and the zero value.

<!-- code: procedure-values.odin -->
<!-- output: output.txt -->

`Bin_Op :: #type proc(a, b: int) -> int` is a procedure type: two `int` parameters and an `int` result. `add` and `sub` match it, so `f: Bin_Op = add` stores the address of `add` in a variable, `f(2, 3)` calls it, and assigning `f = sub` rebinds it. `ops := [?]Bin_Op{add, sub, add}` is an array whose element type is the procedure type; the `[?]` form makes the compiler count the elements.

`apply` takes `fn: Bin_Op` and calls it once per value, which is the callback shape. There are no closures: a procedure literal written inside `main` cannot see `main`'s local variables, only its parameters and constants. A callback that needs state takes a context pointer or a struct by reference, the same way idiomatic C does it, and that is deliberate; the language has no hidden allocation behind a function value.

`greet(name, greeting := "hello")` shows that procedures may have default arguments, which are evaluated at the call site. `greet("Ada")` and `greet("Ada", "hi")` resolve to the same routine. The zero value of a procedure value is `nil`, and only a non-nil value can be called; two procedure values compare equal when they both refer to the same procedure and are both non-nil.
