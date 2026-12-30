package main

import "core:fmt"

Person :: struct {
	name: string,
	age:  int,
}

main :: proc() {
	// %v is the default format for a value; println does the same with
	// spaces between arguments.
	fmt.printf("%v | %v | %v\n", 42, "odin", true)

	// Verbs for the common types.
	fmt.printf("int %d  hex %x  octal %o  binary %b\n", 255, 255, 255, 255)
	fmt.printf("char %c  quote %q  string %s\n", 'A', "line\nbreak", "plain")
	fmt.printf("float %f  two decimals %.2f  general %g\n", 3.14159, 3.14159, 3.14159)

	// Width and padding: right by default, - left-aligns, 0 pads.
	fmt.printf("|%6d|%-6d|%06d|\n", 42, 42, 42)

	// Compound values and their types.
	p := Person{"Ada", 36}
	fmt.printf("%v\n", p)
	fmt.printf("%T\n", p)
	fmt.printf("%T\n", 1.5)

	// %s on an enum prints its name; %d prints its value.
	fmt.printf("enum name %s, value %d\n", Direction.Right, Direction.Right)

	// print, println, printf write to stdout; eprint* to stderr.
	// tprintf formats into the temp allocator: handy for one
	// expression, gone after free_all(context.temp_allocator).
	label := fmt.tprintf("%s is %d", p.name, p.age)
	fmt.println("tprintf:", label)

	// aprintf returns a string allocated from the given allocator
	// (context.allocator by default); you own it and delete it.
	made := fmt.aprintf("built with aprintf: %d", len(label))
	defer delete(made)
	fmt.println(made)
}

Direction :: enum {
	Up,
	Right,
	Down,
}
