---
title: or_return
slug: or-return
chapter: errors-and-handling
order: 1
run: odin run or-return.odin -file
gotcha: "`or_return` hands back the procedure's results exactly as they stand, so a loop that fails halfway returns the partial `total` together with `ok = false`; callers must not read the value when the flag is false, and the outer procedure's last result must be a `bool` or an error type or the compiler says `Cannot assign end value of type 'bool' to 'int' in 'or_return'`."
glossary: [or-return, error-handling]
related: [or-else, optional-allocator-errors]
odin: dev-2026-12
---

Odin has no exceptions. A procedure that can fail returns its result with a trailing `bool` or error value, and the caller checks it. `or_return` is the shorthand for the most common check: "if the trailing value says failure, return from here with what I have." This program shows the manual form, the shorthand, and an explicit error enum.

<!-- code: or-return.odin -->
<!-- output: output.txt -->

`parse_pair` writes the checks out: call, inspect the flag, `return 0, false` when it is false. `sum_all` does the same with `n := strconv.parse_int(text) or_return`. `or_return` evaluates the call, and if its trailing result is `false` (or a non-zero error) it returns from `sum_all` right there, passing along the results `sum_all` has so far. That is why the second call prints `1 false`: the `1` is the partial total accumulated before `"x"` failed. Treat the value as garbage whenever `ok` is false.

The last result of the outer procedure has to be the same kind of failure signal, which is what makes `or_return` composable: a procedure returning `(int, bool)` can use `or_return` on any other `(T, bool)` call, and one returning `(T, My_Error)` on any `(T, My_Error)` call. `first_positive` and `double_first` show the explicit error: an enum of failure reasons, zero value meaning success by convention (here `Empty` is not zero, so `double_first` propagates it). `or_return` works equally for custom error enums and unions.

Reach for `or_return` when the caller would do the same thing on failure — propagate it. When the caller can recover (use a default, try another source), the next example's `or_else` or an explicit `if` is clearer.
