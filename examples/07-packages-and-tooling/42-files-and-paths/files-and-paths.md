---
title: Files and paths
slug: files-and-paths
chapter: packages-and-tooling
order: 4
run: odin run files-and-paths.odin -file
gotcha: "`core:os` file procedures that allocate take an allocator and return the bytes for you to `delete` — there is no hidden buffer — and `filepath.abs` needs the path to exist and follows symlinks, so it returns `Not_Exist` for a path that has not been created yet."
glossary: [file-io, filepath]
related: [the-context, or-return]
odin: dev-2026-12
---

`core:os` reads and writes whole files and streams; `core:path/filepath` works on path strings without touching the disk. This program writes a file in the system's temporary directory, reads it back, and then exercises the path helpers on fixed strings so that nothing printed depends on the machine.

<!-- code: files-and-paths.odin -->
<!-- output: output.txt -->

`os.write_entire_file(path, data)` takes a `[]byte` and returns an `os.Error`, which is `nil` on success. `os.read_entire_file_from_path(path, allocator)` returns `(data: []byte, err: os.Error)`; the bytes come from the allocator you pass and are yours to `delete`, which the example does with a `defer`. Both sides of the example compare what was read against what was written, so the output says `same as written: true` rather than showing a machine-specific path.

`os.temp_dir(context.allocator)` gives the system's scratch directory as an allocated string, and `filepath.join` joins it with a file name using the platform's separator. `filepath.base`, `ext`, `dir`, `stem` and `split` are pure string functions; they handle both separators where the platform allows and never fail. `filepath.clean` folds `.` and `..` lexically (`a/b/../c` becomes `a/c`), while `filepath.abs` resolves against the working directory, follows symlinks, and therefore reports an error for a path that does not exist. `filepath.is_abs` is the one predicate you can print on any machine.

For a program that streams or needs error positions, `os.open` returns a `^File` and `os.read` fills a buffer; `os.close` (and a `defer`) releases it. Whole-file helpers cover most tools, and they go through the same showcase: explicit allocators, explicit errors, and no cleanup left implicit.
