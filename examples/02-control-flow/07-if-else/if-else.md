---
title: If else
slug: if-else
chapter: control-flow
order: 1
run: odin run if-else.odin -file
gotcha: "The braces around every branch are mandatory: `if ok return` without `{}` is a syntax error, and the opening brace must be on the same line as the `if` or `else`."
glossary: [if-initializer]
related: [switch, multiple-return-values]
odin: dev-2026-12
---

Odin's `if` runs a branch based on a `bool`. Chains are built with `else if`, and the condition can be preceded by a declaration whose scope is the whole statement. This example shows both, plus the brace rule that trips people coming from C or Go.

<!-- code: if-else.odin -->
<!-- output: output.txt -->

`grade` is an ordinary `if`/`else if`/`else` chain; each condition is tested top to bottom and the first true one wins. Conditions must be `bool`, so a `b8` or an integer does not work without a comparison.

The second `if` declares `remaining` before the condition. The semicolon separates the declaration from the test, and `remaining` is in scope in the condition and in both branches but not after the closing brace. This is the same form used for `if q, ok := f(); ok` with a two-value procedure.

Every branch is a block. There is no single-statement form, and the compiler rejects a line break before the opening brace, which is what keeps Odin formatting uniform.
