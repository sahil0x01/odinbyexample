package main

import "core:fmt"
import "core:os"

main :: proc() {
	// defer schedules a statement for the moment the surrounding scope
	// ends. Deferred statements run in reverse order.
	defer fmt.println("first deferred, runs last")
	defer fmt.println("second deferred, runs first")
	fmt.println("body of main")

	// The arguments of a deferred call are read when it runs, not when
	// it is deferred, so this prints the final value of i.
	i := 0
	defer fmt.println("deferred saw i =", i)
	i = 42
	fmt.println("i is now", i)

	// Each loop iteration is its own scope, so a defer inside the body
	// runs at the end of every iteration.
	for n in 0..<3 {
		defer fmt.println("  cleanup for", n)
		fmt.println("  working on", n)
	}

	// The everyday use: release a resource on the line after acquiring
	// it, so nothing in between can leak it.
	f, err := os.open("defer.odin")
	assert(err == nil)
	defer os.close(f)
	buffer: [6]u8
	n, _ := os.read(f, buffer[:])
	fmt.printf("file starts with %q\n", string(buffer[:n]))
}
