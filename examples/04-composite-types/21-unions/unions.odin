package main

import "core:fmt"

// A union holds exactly one of its variants at a time, plus which one.
Value :: union { int, f64, string }

// #no_nil removes the empty state and stores the union inline.
Strict :: union #no_nil { int, [4]u8 }

// Unions of structs model alternatives: a shape is a circle or a rect.
Circle :: struct { radius: f64 }
Rect :: struct { width, height: f64 }
Shape :: union { Circle, Rect }

area :: proc(s: Shape) -> f64 {
	#partial switch v in s {
	case Circle: return 3.141592653589793 * v.radius * v.radius
	case Rect:   return v.width * v.height
	}
	return 0
}

main :: proc() {
	v: Value = 7
	fmt.println("holds:", v, "| static type is Value:", type_of(v) == Value)

	// v.(T) succeeds only for the active variant; the two-value form
	// reports it instead of panicking.
	if i, ok := v.(int); ok {
		fmt.println("asserted int:", i + 1)
	}
	v = "seven"
	switch _ in v {
	case int:    fmt.println("int:", v.(int))
	case f64:    fmt.println("float:", v.(f64))
	case string: fmt.println("string:", v.(string))
	}

	// A plain union has a nil state before it is assigned; #no_nil
	// does not, and its zero value is its first variant.
	empty: Value
	fmt.println("empty is nil:", empty == nil, "| sizes:", size_of(Value), size_of(Strict))
	strict: Strict
	first, is_int := strict.(int)
	fmt.println("strict zero:", first, is_int)

	shapes := []Shape{Circle{2}, Rect{3, 4}}
	total := 0.0
	for s in shapes {
		total += area(s)
	}
	fmt.printf("total area: %.2f\n", total)
}
