package main

import "core:fmt"

// :: declares a constant. Without a type it is untyped and adapts to
// whatever the surrounding expression needs.
TAU :: 6.283185307179586

// A typed constant is fixed at declaration. The second colon introduces
// the value.
TAX_RATE : f32 : 0.1

// Compound values can be constants too. They are read-only.
WEEKDAYS :: [5]string{"mon", "tue", "wed", "thu", "fri"}
GREETING :: "hello"

main :: proc() {
	// The untyped TAU becomes an f32 here...
	circumference: f32 = TAU * 2.0
	fmt.printf("f32 circumference: %.6f\n", circumference)

	// ...and an f64 here.
	fmt.printf("f64 circumference: %.6f\n", TAU * 2.0)

	// TAX_RATE cannot do that: it is an f32 everywhere, so mixing it
	// with an f64 needs an explicit conversion.
	price := 100.0
	fmt.println("tax:", price * f64(TAX_RATE))

	// Constants of compound types are values, not variables.
	// WEEKDAYS[0] = "x" does not compile.
	fmt.println("first day:", WEEKDAYS[0], "count:", len(WEEKDAYS))
	fmt.println(GREETING + " world")
}
