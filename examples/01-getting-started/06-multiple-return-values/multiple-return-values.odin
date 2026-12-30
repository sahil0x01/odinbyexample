package main

import "core:fmt"

// A value plus an ok flag is Odin's most common shape for "this might
// not work". Naming the results allows the bare return.
safe_divide :: proc(a, b: int) -> (quotient: int, ok: bool) {
	if b == 0 {
		return // quotient is 0 and ok is false
	}
	quotient = a / b
	ok = true
	return
}

main :: proc() {
	// The results can be destructured in an if statement; the new
	// variables exist in every branch.
	if q, ok := safe_divide(10, 2); ok {
		fmt.println("10 / 2 =", q)
	} else {
		fmt.println("refused")
	}

	// Use _ for a result you do not need.
	if _, ok := safe_divide(3, 0); !ok {
		fmt.println("3 / 0 refused")
	}

	// Or assign them like any other pair of values.
	q, ok := safe_divide(9, 4)
	fmt.println("9 / 4 =", q, ok)
}
