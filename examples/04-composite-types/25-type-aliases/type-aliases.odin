package main

import "core:fmt"

// An alias does NOT create a new type. Meters and f64 are the same
// type under two names, so they mix freely.
Meters :: f64

// Alias of a struct: all the fields, same identity.
Point :: struct { x, y: int }
Vec :: Point

// An alias to a generic instantiation can tame a long type name.
Int_Table :: map[string]int

// :: on an existing type name is the alias; there is no = form.
make_point :: proc(x, y: int) -> Vec {
	return Vec{x, y}   // a Vec literal, same type as Point
}

main :: proc() {
	distance: Meters = 100
	plain: f64 = 2.5
	fmt.println("alias mixes with base:", distance + plain, "| size:", size_of(Meters))

	// Because they are the same type, a ^Meters and a ^f64 are the
	// same pointer, and passing between procedures is free.
	show_f64 :: proc(v: f64) -> f64 { return v * 2 }
	fmt.println("passed to f64 proc:", show_f64(distance))

	// The struct alias is the same type: Point and Vec interoperate
	// with no conversion at all.
	p := Point{1, 2}
	v: Vec = p
	v.y = 20
	fmt.println("point:", p, "| vec:", v, "| same type:", type_of(p) == type_of(v))

	fmt.println("made:", make_point(3, 4))

	// Alias a map to read better in signatures.
	table: Int_Table
	defer delete(table)
	table["one"] = 1
	fmt.println("table:", table["one"], "| type:", type_of(table) == map[string]int)

	// An alias can name a procedure type too.
	Callback :: proc(int) -> int
	double :: proc(x: int) -> int { return x * 2 }
	cb: Callback = double
	fmt.println("callback:", cb(21))
}
