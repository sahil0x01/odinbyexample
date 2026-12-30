package main

import "core:fmt"

main :: proc() {
	// := declares a variable and infers its type from the value.
	price := 10

	// = assigns to a variable that already exists. Its type is fixed.
	price = 12

	// A declaration with only a type starts at the zero value of that
	// type: 0, 0.0, false, "" or nil.
	total: int
	label: string
	ready: bool
	fmt.println("zero values:", total, label == "", ready)

	// An inner block can read and assign the outer variable.
	{
		price = 20
		fmt.println("assigned in block:", price)
	}
	fmt.println("after block:", price)

	// A block may also declare a new variable with the same name, which
	// hides the outer one until the block ends. This example does not,
	// because -vet treats that shadowing as an error.
	fmt.println("size_of(int):", size_of(price))
}
