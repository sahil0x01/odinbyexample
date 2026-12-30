package main

import "core:fmt"

grade :: proc(score: int) -> string {
	if score >= 90 {
		return "A"
	} else if score >= 80 {
		return "B"
	} else if score >= 70 {
		return "C"
	} else {
		return "F"
	}
}

main :: proc() {
	score := 83
	fmt.println("grade:", grade(score))

	// An if can declare a variable first. It is visible in the
	// condition and in every branch, and nowhere else.
	if remaining := 100 - score; remaining <= 10 {
		fmt.println("nearly full marks,", remaining, "missing")
	} else {
		fmt.println("missing", remaining, "points")
	}

	// Braces are required even for one-statement branches.
	if score >= 50 {
		fmt.println("passed")
	}
}
