package main

import "core:c"
import "core:c/libc"
import "core:fmt"

// A foreign import names a library for the linker. "system:c" is the
// platform's C runtime (libSystem on macOS, libc on Linux); a path to
// a .a/.lib or a system library name works the same way.
foreign import extra "system:c"

// Inside a foreign block, a procedure with a --- body is a declaration:
// the symbol comes from that library, not from Odin code. C's calling
// convention is the default.
foreign extra {
	@(link_name = "isdigit")
	c_isdigit :: proc(ch: c.int) -> c.int ---
}

main :: proc() {
	// core:c/libc already declares a large part of the C standard
	// library, so most programs never write a foreign block by hand.
	fmt.println("strlen of 'hellope':", libc.strlen(cstring("hellope")))
	fmt.println("abs(-7):", libc.abs(c.int(-7)))

	// Our own declaration of isdigit, mapped to the C symbol by name.
	fmt.println("isdigit('7'):", c_isdigit(c.int('7')) != 0)
	fmt.println("isdigit('x'):", c_isdigit(c.int('x')) != 0)

	// The C types live in core:c: c.int is C's int (32 bits on all
	// supported targets), c.size_t the unsigned size type.
	fmt.println("sizeof(c.int):", size_of(c.int), "| sizeof(c.size_t):", size_of(c.size_t))

	// A cstring is a NUL-terminated pointer. String literals convert
	// to it; a raw pointer into an Odin string must already be
	// NUL-terminated, so keep to cstring(...) on literals like these.
	path := cstring("/tmp/not-real")
	fmt.println("C sees the first byte:", libc.strlen(path) > 0)
}
