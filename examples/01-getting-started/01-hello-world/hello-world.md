---
title: Hello world
slug: hello-world
chapter: getting-started
order: 1
run: odin run hello-world.odin -file
gotcha: "`odin run` takes a package directory, not a file: `odin run hello-world.odin` fails with `ERROR: odin run takes a package/directory as its first argument` and suggests the fix, `odin run hello-world.odin -file`."
glossary: [package-main, odin-run]
related: [values, procedures]
odin: dev-2026-12
---

Every Odin program starts with a package declaration and a `main` procedure. This one prints "Hellope!", the greeting Odin examples use in place of "hello world". Save it as `hello-world.odin` and run it without building a project first.

<!-- code: hello-world.odin -->
<!-- output: output.txt -->

`package main` is what makes a file an executable rather than a library; the compiler looks for `main :: proc()` inside it. `import "core:fmt"` brings in the formatting package from the standard library, and `fmt.println` writes its arguments to stdout followed by a newline. `main :: proc() { ... }` declares `main` as a constant procedure: `::` binds a name once, which is how Odin declares every procedure.

To produce a standalone binary instead, run `odin build hello-world.odin -file -out:hello-world` and then `./hello-world`. Everything on this site is a single `package main` file, so every run line uses `-file`.
