---
title: Packages and imports
slug: packages-and-imports
chapter: packages-and-tooling
order: 1
run: odin run packages-and-imports.odin -file
gotcha: "An import with no alias takes the last path element as the package name (`core:path/filepath` is `filepath`), and an import that is never used is a compile error (`'strings' declared but not used`), not a warning."
glossary: [package, import]
related: [formatting, vendor-libraries]
odin: dev-2026-12
---

A folder is a package. Every `.odin` file in it starts with the same `package` line, sees every other file's declarations, and is imported by other packages through the folder's path. This program stays in one file but shows the import spellings and the two attributes you will meet when a package grows.

<!-- code: packages-and-imports.odin -->
<!-- output: output.txt -->

`import "core:fmt"` makes `fmt` available for the rest of the file, named after the last element of the path. `import str "core:strings"` renames it: only `str` exists, so `str.join` is how the example calls the standard library's string joiner. The standard library collections are `core:` (and `base:` for the runtime's built-ins); `vendor:` holds third-party packages compiled with the compiler. The import must be used: an unused import is a compile error, which keeps the import list honest.

There are no private imports or header files. `@(private)` on a declaration makes it visible only inside its own file; `@(private="package")` (the default when you write just `@(private)`) hides it from other packages. `@(export)` gives a procedure external linkage so that C code linked with the package can call it, and it is ignored for internal calls.

A single file can only belong to one package, so a multi-package example would need a folder tree with a `main` package importing the others by relative path (`import "mylib"`). Every example on this site is a single `package main` file, which keeps each program runnable with `odin run file.odin -file`; the package rules above are all you need to split one into several files later.
