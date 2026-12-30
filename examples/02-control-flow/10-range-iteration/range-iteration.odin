package main

import "core:fmt"

Vec2 :: struct { x, y: f32 }

main :: proc() {
	scores := [5]int{70, 85, 90, 60, 95}

	// for v, i in walks a collection in order: element first, then
	// index. Either one may be _.
	for score, i in scores {
		fmt.println("score", i, "=", score)
	}

	// Taking &v gives a pointer to each element, so the collection can
	// be changed in place.
	for &score in scores {
		score += 5
	}
	fmt.println("curved:", scores)

	// A string yields each rune together with the byte index where it
	// starts.
	for r, i in "odin" {
		fmt.printf("  %c at byte %d\n", r, i)
	}

	// #soa arrays iterate as if they were arrays of structs. Chapter 5
	// covers them properly.
	positions := #soa[]Vec2{{1, 2}, {3, 4}}
	for p, i in positions {
		fmt.println("position", i, "=", p)
	}
}
