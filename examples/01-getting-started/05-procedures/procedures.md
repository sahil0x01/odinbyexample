---
title: Procedures
slug: procedures
chapter: getting-started
order: 5
run: odin run procedures.odin -file
gotcha: "A procedure with named results does not return them by falling off the end: a body with more than one statement and no `return` fails with `Missing return statement at the end of the procedure 'divide'`."
glossary: [proc, caller-location]
related: [multiple-return-values, defer]
odin: dev-2026-12
---

A procedure is declared with `proc`, bound to a name with `::`, and called with parentheses. This program shows two conventions you will see in every Odin codebase, named results with a bare `return` and `#caller_location`, plus the ordinary block form every procedure body uses.

<!-- code: procedures.odin -->
<!-- output: output.txt -->

Results can be named, as in `divide`. The names are ordinary variables inside the body, already set to their zero values, and a `return` with nothing after it hands them back. The call site can then destructure them with `:=` or ignore one with `_`.

`square` is the plain form: parameters, a return type, and a block that ends in `return`. Older Odin releases allowed a single-statement body to be written as `proc(x: int) -> int do return x * x`; the current compiler rejects `do` here and wants braces.

`audit` has a parameter with the default value `#caller_location`. The compiler fills it in at each call site with a `runtime.Source_Code_Location` holding `file_path`, `line`, `column` and `procedure`. Any parameter whose default is `#caller_location` gets this treatment, which is why `assert`, `make` and the allocators can print where they were called from. `file_path` is the path as the compiler saw it, which is usually absolute, so this example prints only the procedure and the line.
