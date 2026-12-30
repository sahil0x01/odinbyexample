---
title: Assertions and panics
slug: assertions-and-panics
chapter: errors-and-handling
order: 3
run: odin run assertions-and-panics.odin -file
exit: 42
gotcha: "A failed `assert` or `panic` is not recoverable in dev-2026-12 (`recover` does not exist): it prints `<absolute path>(line:col) panic: message` and exits with status 133, and `-disable-assert` deletes `assert` checks while `ensure` always stays."
glossary: [assert, panic]
related: [or-return, booleans]
odin: dev-2026-12
---

There are bugs that should stop the program at the point they are found, not propagate as an error. Odin's tools for those are `assert`, `ensure`, `unreachable` and `panic`, and all three of the first three funnel through the same handler the fourth uses. This program shows a passing assert, the `ensure` variant that survives `-disable-assert`, an `unreachable` branch, and a custom failure handler that makes the panic output deterministic.

<!-- code: assertions-and-panics.odin -->
<!-- output: output.txt -->

`assert(len(values) > 0, "average of an empty slice")` checks a contract the caller is supposed to uphold. When it holds, nothing happens; when it fails, the default handler prints the absolute file path, the line, `runtime assertion: average of an empty slice` and exits with 133. The default message, if you omit the second argument, is the condition text. `ensure` is the same check but is never compiled out: `assert` disappears under `-disable-assert` (and `ODIN_DISABLE_ASSERT` becomes true for `when`), so use `ensure` for the checks you want in release builds too.

`unreachable()` in `kind_of` tells the compiler no `case` was missed and the end of the procedure cannot be reached; if it is, the program traps. The compiler uses the promise for its exhaustiveness checks, which is why a `switch` that returns a value from every case does not need a fallback return after it.

Every failure goes through `context.assertion_failure_proc`. The `report` procedure installed before the `panic` prints `panic: this program stops here (line 51)` and calls `os.exit(42)`; it receives `loc`, so a real handler can print the location or log it. That is how this example's output stays the same on every machine, and the `exit: 42` in its front matter makes `verify.sh` accept the non-zero status. Note what is *not* available: `recover`. A panic aborts immediately and deferred statements do **not** run, so use assertions for programmer errors, never for input validation.
