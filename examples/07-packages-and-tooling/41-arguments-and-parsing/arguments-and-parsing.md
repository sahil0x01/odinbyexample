---
title: Arguments and parsing
slug: arguments-and-parsing
chapter: packages-and-tooling
order: 3
run: odin run arguments-and-parsing.odin -file
gotcha: "`flags.parse` expects the argument list *without* the program name (`os.args[1:]`); passing `os.args` whole makes it treat the program path as the first positional, and `-level 3` is not a value: Odin-style flags take the value attached (`-level:3` or `-level=3`)."
glossary: [os-args, flags]
related: [files-and-paths, formatting]
odin: dev-2026-12
---

A command-line program gets its arguments from `os.args`, turns text into numbers with `core:strconv`, or hands a whole list to `core:flags` to fill a struct. This program shows all three, with a fixed argument slice so that the printed result is the same on every run.

<!-- code: arguments-and-parsing.odin -->
<!-- output: output.txt -->

`os.args` is a `[]string` of the command line, with the program name first. Under `odin run arguments-and-parsing.odin -file` the program name is the file's stem; a built binary reports the path it was invoked as. `len(os.args) - 1` is the number of real arguments.

`strconv.parse_int` takes a string and a base (0 means "guess from the prefix", so `0x10` is 16), and returns the value with an `ok` flag; `parse_f64`, `parse_bool`, `parse_u32` and friends follow the same shape. A malformed string gives `0, false` rather than an error value, which pairs naturally with `or_else` for defaults.

`Options` is an ordinary struct whose fields are the flags. `flags.parse(&opts, args)` fills it from `args` in Odin's own flag style: `-verbose` sets a `bool`, `-output:out.txt` or `-output=out.txt` sets a value, a field tagged `args:"pos=0"` takes the first positional, and underscores in field names become dashes on the command line (`--special-int` becomes `-special-int`). The function returns a structured parse error instead of exiting; `flags.parse_or_exit` is the variant that prints usage and exits, and `flags.write_usage` prints the generated help. In a real program the argument list is `os.args[1:]`.
