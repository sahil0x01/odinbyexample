---
title: Formatting
slug: formatting
chapter: packages-and-tooling
order: 2
run: odin run formatting.odin -file
gotcha: "`fmt.tprintf` formats into `context.temp_allocator`, so the string it returns is dead after the next `free_all(context.temp_allocator)` or at the end of the scope that set it; use `fmt.aprintf` (which allocates and is yours to `delete`) for a string that must outlive the expression."
glossary: [fmt-verbs, tprintf]
related: [strings-and-runes, the-context]
odin: dev-2026-12
---

`core:fmt` is the standard library's formatted output. `print` and `println` cover most everyday output; `printf` and the `tprintf`, `aprintf` family give you the verb syntax inherited from C, with a few Odin additions and simplifications. This program tours the verbs and the three families.

<!-- code: formatting.odin -->
<!-- output: output.txt -->

`%v` is the value in its default form, and works on anything, including structs (`%v` on a `Person` prints `Person{name = "Ada", age = 36}`). `%T` prints the type as the compiler writes it (`Person`, `f64`). The typed verbs handle the rest: `%d`, `%x`, `%o`, `%b` for integers in bases 10, 16, 8 and 2; `%c` for a code point; `%q` for a quoted string; `%f` and `%g` for floats. Width and flags follow the percent sign: `%6d` right-aligns in six columns, `%-6d` left-aligns, `%06d` zero-pads, and `%.2f` keeps two decimal places.

Enums are printed by name with `%s` and by value with `%d`. Booleans have `%t`. Compound values print recursively with the field names of structs and the elements of arrays; `%#v` adds newlines and indentation for a long value, and `%w` prints something closer to Odin source.

The three output paths are worth keeping straight. `fmt.print*` writes to stdout, `fmt.eprint*` to stderr. `fmt.tprintf` returns a formatted string in `context.temp_allocator`: the zero-cost way to build a message passed directly to another call, invalid once the temp allocator is freed. `fmt.aprintf` takes an allocator (the default is `context.allocator`), returns a string you own and must `delete`. `fmt.sbprintf` writes into a `strings.Builder` when you are appending to one piece by piece.
