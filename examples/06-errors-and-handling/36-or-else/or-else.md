---
title: or_else and Maybe
slug: or-else
chapter: errors-and-handling
order: 2
run: odin run or-else.odin -file
gotcha: "`or_else` on a `Maybe(T)` and `.?` are different operations: `maybe or_else default` returns a `T`, while `maybe.?` asserts a value is present and panics on `nil`; the safe unwrap is `if v, ok := maybe.?; ok`."
glossary: [or-else, maybe]
related: [or-return, maps]
odin: dev-2026-12
---

`or_else` is the recovery half of the error-handling family: it supplies a default when the trailing result of an expression says "no value". `Maybe(T)` is a built-in union of `T` and `nil` for results that are genuinely optional rather than failed. This program uses both.

<!-- code: or-else.odin -->
<!-- output: output.txt -->

`settings["host"] or_else "127.0.0.1"` returns the stored value, or the default when the key is missing. The same syntax works for any expression ending in a `bool` or error result: `strconv.parse_int("forty-two") or_else -1` gives `-1`. The right-hand side may be a call, and it is evaluated only when needed, which is why "(building fallback)" prints once, for the missing key and not for the ones that were present.

`lookup` returns `Maybe(string)`. A `Maybe` is a union with one `T` variant plus `nil`, so `found.?` unwraps it and `found == nil` tests the empty state. Unwrapping with `.?` when it is `nil` panics; `if tls, ok := lookup(...).?; ok` is the two-value form that does not. Inside an `if` the unwrapped value is a normal `string`.

Prefer `or_else` when the caller has a sensible default and does not care why the value is missing. Prefer `Maybe` in a return type when "nothing" is a legitimate answer (no such setting, no match found) rather than an error, and let the caller decide whether absence is a failure. Neither is for conditions that need a diagnostic; that is an error enum or `or_return`.
