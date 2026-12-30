---
title: Foreign imports
slug: foreign-imports
chapter: bits-bindings-and-images
order: 3
run: odin run foreign-imports.odin -file
gotcha: "Declaring a foreign procedure that `core:c/libc` has already declared fails with `Redeclaration of foreign procedure 'strlen' with different type signatures`, and the foreign procedure's body is `---` (three dashes), not `{}` or a semicolon."
glossary: [foreign-import, libc]
related: [vendor-libraries, packages-and-imports]
odin: dev-2026-12
---

Odin calls C directly through `foreign` declarations. `foreign import name "system:lib"` asks the linker for a library; inside a `foreign name { ... }` block, a procedure declared with `---` instead of a body is resolved to the symbol of the same name in that library. Sometimes the whole declaration is already written for you in `core:c/libc`; this program shows both.

<!-- code: foreign-imports.odin -->
<!-- output: output.txt -->

`foreign import extra "system:c"` names the platform's C runtime: `libSystem` on macOS and `libc` on Linux — `"system:"` lets the linker find it where the toolchain keeps it. A path to a `.a` archive or a bare library name works the same way. The `foreign extra { ... }` block makes every declaration inside it belong to that library. The default calling convention is C's.

`@(link_name = "isdigit") c_isdigit :: proc(ch: c.int) -> c.int ---` declares a procedure with no Odin body. The `link_name` attribute is optional; it lets the Odin name differ from the C symbol and is how you avoid the redeclaration error you would get by declaring `strlen` again while `core:c/libc` already has it. The types come from `core:c`, where `c.int` is C's 32-bit `int` on every target and `c.size_t` matches the platform's size type.

Most of the time you do not write a foreign block at all: `core:c/libc` has `strlen`, `abs`, the allocator functions and much of the standard library, ready to call. Use it for one or two functions from a library with no vendor package; if you find yourself declaring many, the library deserves a binding package of its own. A `cstring` is a NUL-terminated pointer, and only literal conversions are safe without checking that the bytes are terminated.
