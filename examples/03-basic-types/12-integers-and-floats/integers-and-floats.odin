package main

import "core:fmt"

main :: proc() {
	// Fixed-width integers wrap around on overflow. There is no trap,
	// in any build mode: 250 + 10 lands back near zero.
	tiny: u8 = 250
	tiny += 10
	fmt.println("u8 250 + 10 =", tiny, "(max is", max(u8), ")")

	// Signed division truncates toward zero, and % keeps the sign of
	// the dividend.
	fmt.println("-7 / 2 =", -7 / 2, "  -7 % 2 =", -7 % 2)

	// f32 has about 7 significant digits, f64 about 16. The gap shows
	// up as soon as the value is printed in full.
	third32: f32 = 1.0 / 3.0
	third64: f64 = 1.0 / 3.0
	fmt.printf("f32 %.9g\n", third32)
	fmt.printf("f64 %.17g\n", third64)

	// Arithmetic mixing integer types or sizes is an error, but
	// literals adapt. Convert explicitly when both sides are typed.
	i := 7
	scale: f32 = 0.5
	fmt.println("mixed via conversion:", f32(i) * scale)
	fmt.println("clamp:", clamp(120, 0, 100), "abs:", abs(-9), "min:", min(i, 3), "max:", max(i, 3))
}
