---
title: Switch
slug: switch
chapter: control-flow
order: 2
run: odin run switch.odin -file
gotcha: "`ODIN_DEBUG` is false unless you pass `-debug`: a plain `odin run` or `odin build` compiles the `else` branch of `when ODIN_DEBUG`, so runtime checks and `assert`s you expected to be on may not be."
glossary: [type-switch, when]
related: [if-else, unions]
odin: dev-2026-12
---

Odin's `switch` is a multi-way branch that comes in three runtime forms and one compile-time form. This program exercises all of them: a tag with value cases, a tagless chain of conditions, a type switch over `any`, and `when`.

<!-- code: switch.odin -->
<!-- output: output.txt -->

With a tag, each `case` lists one or more values, and ranges such as `9..=17` are allowed; a `case:` with nothing after it is the default and runs when nothing else matched. There is no implicit fall-through, so the `break` you would write in C is unnecessary; the explicit `fallthrough` statement copies the next case's body in, which is what prints "one or two".

Without a tag, `switch { case cond: }` evaluates each condition in order, which reads better than a long `else if` chain. `switch _ in value` is a type switch: the cases are types, and the body can use a type assertion such as `setting.(int)` to recover the value. Over a union the compiler insists that every variant is handled unless you write `#partial switch`.

`when` looks like a switch but runs while compiling. Only the chosen branch exists in the binary, which is how Odin does platform code: `when ODIN_OS == .Darwin { ... }`. The condition must be a constant, and the values it reads come from the build flags: `ODIN_DEBUG` is true only when you pass `-debug`, which is why this run prints the `else` branch. Rerun with `odin run switch.odin -file -debug` and the last line changes.
