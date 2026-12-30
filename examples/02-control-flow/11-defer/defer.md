---
title: Defer
slug: defer
chapter: control-flow
order: 5
run: odin run defer.odin -file
gotcha: "Unlike Go, a deferred call's arguments are evaluated when the deferred statement runs, not when it is deferred, so `defer fmt.println(i)` prints the value `i` has at scope exit."
glossary: [defer]
related: [fixed-arena, the-context]
odin: dev-2026-12
---

`defer` runs a statement when the enclosing scope ends instead of where it is written. It is how Odin releases resources: open a file and `defer` its close on the next line, allocate and `defer delete`, lock and `defer` the unlock. This program shows the ordering rules and the one that differs from Go.

<!-- code: defer.odin -->
<!-- output: output.txt -->

Deferred statements in a scope run last-in-first-out, so the two `println` calls at the top print in the reverse of the order they were written. Each iteration of a `for` body is a scope, which is why the "cleanup" lines interleave with the "working on" lines rather than following all of them.

The deferred `println` of `i` prints `42`, not `0`. Odin evaluates the arguments of a deferred call when the call finally runs, so the statement sees the final value of `i`. If you need the value at defer time, copy it into a new variable first.

A deferred statement only runs when its scope exits normally. A failed `assert` or an explicit `panic` aborts the process immediately, and the compiler will even tell you a `defer` is unreachable when the scope ends in a call that never returns.
