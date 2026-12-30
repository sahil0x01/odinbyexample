package main

import "core:fmt"

// Naming the results makes them zero-initialized locals inside the body.
// A bare return hands back whatever they hold.
divide :: proc(a, b: int) -> (quotient: int, remainder: int) {
	quotient = a / b
	remainder = a % b
	return
}

square :: proc(x: int) -> int {
	return x * x
}

// #caller_location captures the line that called the procedure, which
// is how assert and the allocators report where a problem came from.
audit :: proc(message: string, loc := #caller_location) {
	fmt.printf("%s in %s at line %d\n", message, loc.procedure, loc.line)
}

main :: proc() {
	q, r := divide(17, 5)
	fmt.println("17 / 5 =", q, "remainder", r)

	fmt.println("square(7) =", square(7))

	audit("saved")
}
