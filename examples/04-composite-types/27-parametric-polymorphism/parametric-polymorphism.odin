package main

import "base:intrinsics"
import "core:fmt"

// $T is a polymorphic type parameter, inferred at each call site.
first :: proc(values: []$T) -> T {
	return values[0]
}

// where constrains the type parameter using intrinsics' predicates.
largest :: proc(values: []$T) -> T where intrinsics.type_is_numeric(T) {
	best := values[0]
	for v in values { best = max(best, v) }
	return best
}

// Polymorphic types take a typeid parameter, so Stack(int) and
// Stack(string) are different instantiations.
Stack :: struct($T: typeid) { items: [dynamic]T }

push :: proc(s: ^Stack($T), value: T) {
	append(&s.items, value)
}

// $N is a compile-time integer inferred from a value's length; the
// return type writes N without the dollar sign.
duplicate :: proc(values: [$N]int) -> [N]int {
	out: [N]int
	for v, i in values {
		out[i] = v * 2
	}
	return out
}

main :: proc() {
	fmt.println(first([]int{7, 9, 1}), first([]string{"odin", "go"}))

	// The constraint is checked at compile time: largest does not
	// compile for []string, because strings are not numeric.
	fmt.println("largest:", largest([]f32{1.5, 9.25, 3.0}), largest([]i64{-4, 8}))
	fmt.println("result is f32:", type_of(largest([]f32{1})) == f32)

	numbers: Stack(int)
	defer delete(numbers.items)
	push(&numbers, 1)
	push(&numbers, 2)
	words: Stack(string)
	defer delete(words.items)
	push(&words, "a")
	fmt.println("numbers:", numbers.items, "| words:", words.items)

	doubled := duplicate([3]int{1, 2, 3})
	fmt.println("doubled:", doubled, "| len:", len(doubled))

	// typeid_of gives a runtime handle for a type, generic or not.
	value := first([]f64{3.5, 1.0})
	fmt.println("first f64:", value, "| typeid is f64:", typeid_of(type_of(value)) == typeid_of(f64))
}
