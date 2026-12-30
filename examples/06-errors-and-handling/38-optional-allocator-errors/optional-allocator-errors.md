---
title: Optional allocator errors
slug: optional-allocator-errors
chapter: errors-and-handling
order: 4
run: odin run optional-allocator-errors.odin -file
gotcha: "`#optional_allocator_error` is written after the result list (`-> ([]int, runtime.Allocator_Error) #optional_allocator_error`); it is what allows a caller to write `a := make_filled(3, 7)` with a single value, while without the tag the same call fails with `Assignment count mismatch '1' = '2'`."
glossary: [allocator-error, optional-allocator-error]
related: [or-return, the-context, custom-allocator]
odin: dev-2026-12
---

Allocating procedures in Odin can fail with `runtime.Allocator_Error`, and the standard library reports that as a trailing result you may or may not want. `#optional_allocator_error` is the declaration that makes the error droppable: the procedure still returns it, callers that check get it, and callers that cannot do anything about a failed allocation can ignore it with a plain assignment. This program shows a procedure tagged that way, an `or_return` chain over it, and an explicit check.

<!-- code: optional-allocator-errors.odin -->
<!-- output: output.txt -->

`make_filled` returns `([]int, runtime.Allocator_Error)` with the tag after the result list. `.None` is success. The first call in `main` assigns one result: `hopefully := make_filled(3, 7)`. Without `#optional_allocator_error` that line would not compile, because a two-result call cannot be assigned to one name; the tag is the promise that dropping the error is intended for this procedure.

`copy_twice` does care. `first := make_filled(n, 1) or_return` unwraps the slice and, if the error is not `.None`, returns it to its own caller right away. Its signature ends in the same `runtime.Allocator_Error`, which is what makes the propagation type-check. This is the same mechanism as `or_return` over a `bool`, with the error enum in the last position.

The last part shows the explicit form: keep both results and compare `alloc_err != .None`. That is what a procedure that wants to fall back (to a heap allocation, a default value, or an error message) should do. Most programs can ignore allocator errors until they swap in an arena; the tag lets the same standard-library procedure serve both callers.
