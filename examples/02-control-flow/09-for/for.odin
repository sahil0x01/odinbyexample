package main

import "core:fmt"

main :: proc() {
	// The three-clause form: init, condition, post statement.
	for i := 0; i < 3; i += 1 {
		fmt.println("clause:", i)
	}

	// A range with ..< excludes its end; ..= includes it.
	for i in 0..<3 {
		fmt.println("..< :", i)
	}
	for i in 1..=3 {
		fmt.println("..= :", i)
	}

	// for cond loops while the condition holds.
	n := 1
	for n < 100 {
		n *= 3
	}
	fmt.println("first power of 3 >= 100:", n)

	// Use _ when the index is not needed; a plain for {} never ends
	// until break.
	total := 0
	for _ in 0..<5 {
		total += 2
	}
	fmt.println("total:", total)

	// continue skips to the next iteration and break leaves the loop.
	for i in 0..<10 {
		if i % 2 == 0 {
			continue
		}
		if i > 5 {
			break
		}
		fmt.println("odd:", i)
	}
}
