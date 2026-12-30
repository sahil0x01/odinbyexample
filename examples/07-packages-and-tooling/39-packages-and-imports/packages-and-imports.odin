package main

import "core:fmt"
// An import may take an alias: the package is then called by that name.
import str "core:strings"

// Omitting the alias takes the last path element as the package name:
// "core:fmt" is fmt, "core:strings" is strings.
//
// Within a single file everything shares the file's package. A folder
// is a package: every .odin file in it must declare the same package
// line, and other packages import the folder by its path.

// @(private) hides a declaration from other files in the same package.
@(private)
helper :: proc() -> int {
	return 42
}

// @(export) gives the procedure external linkage, for foreign callers.
@(export)
exported_add :: proc(a, b: i32) -> i32 {
	return a + b
}

main :: proc() {
	fmt.println("in-package call:", fmt.tprintf("%d", helper()))

	// str is the alias for core:strings declared above.
	joined := str.join({"odin", "by", "example"}, "-", context.allocator)
	defer delete(joined)
	fmt.println("aliased import:", joined)

	// Imported names are ordinary values: a procedure can be stored
	// and called through a variable like any other.
	print := fmt.println
	print("called through a procedure value:", exported_add(20, 22))
}
