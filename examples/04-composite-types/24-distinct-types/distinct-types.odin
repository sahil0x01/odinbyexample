package main

import "core:fmt"

// Meters is a distinct type: the same bytes as f64, but not an f64.
// Values of distinct types do not mix with their base type or with
// each other without an explicit conversion.
Meters :: distinct f64
Feet :: distinct f64

// Procedures take the distinct type in their signature, so a Meters
// value can only be passed to something that asked for Meters.
to_feet :: proc(m: Meters) -> Feet {
	return Feet(f64(m) * 3.28084)
}

// A distinct type over a slice can carry procedures that give the
// underlying data a meaning, without changing its layout.
User_ID :: distinct int
Tag :: distinct []u8

tag_len :: proc(t: Tag) -> int {
	return len(t)
}

main :: proc() {
	distance := Meters(100)
	fmt.println("in meters:", distance, "| in feet:", to_feet(distance))

	// Explicit conversion is the only way between a distinct type and
	// its base type. Meters(10) + 1.0 does not compile.
	raw := f64(distance)
	fmt.println("raw f64 arithmetic:", raw + 1.0, "| back to Meters:", Meters(raw + 1.0))

	// Feet and Meters are both f64 underneath and still cannot be
	// added or compared without converting. That is the point.
	height := Feet(6)
	fmt.println("height in feet:", height, "| as raw:", f64(height) > 5)

	// Distinct integer types keep IDs from being mixed up.
	add := proc(a, b: User_ID) -> User_ID { return a + b }
	fmt.println("user id:", add(10, 32))

	// A distinct slice type still slices, divorces nothing, and has
	// size of a slice. len works directly; custom procedures add more.
	data := Tag([]u8{'o', 'd', 'i', 'n'})
	fmt.println("tag:", string(data[:]), "| len:", len(data), "| via proc:", tag_len(data))
}
