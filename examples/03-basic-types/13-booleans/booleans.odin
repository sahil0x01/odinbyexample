package main

import "core:fmt"

main :: proc() {
	// bool is the type conditions require: if, for, switch and && || !
	// all take it. It is one byte.
	ready := true
	empty := len("") == 0
	fmt.println(ready, empty, !ready, ready && !empty, ready || empty)
	fmt.println("size_of(bool) =", size_of(bool))

	// b8, b16, b32 and b64 are distinct types for interop and bit
	// twiddling. They do not convert to bool implicitly.
	flag: b8 = true
	fmt.println("b8:", flag, "size", size_of(b8), "equals true:", flag == true)
	if flag {
		fmt.println("a b8 works directly as a condition")
	}

	// && and || short-circuit: the right side is not evaluated when the
	// left decides the result. &&= and ||= are there too.
	calls := 0
	check :: proc(calls: ^int) -> bool {
		calls^ += 1
		return true
	}
	a := false && check(&calls)
	b := true || check(&calls)
	c := true && check(&calls)
	fmt.println("short-circuit results:", a, b, c, "calls:", calls)

	// There are no truthy values: an int or a pointer is an error
	// where a bool is expected.
	count := 1
	fmt.println("compare explicitly:", count != 0, count > 0)
}
