package main

import "core:fmt"

Point :: struct {
	x, y: int,
}

// A procedure that changes its argument takes a pointer. ^T is the
// type "pointer to T".
scale :: proc(p: ^Point, factor: int) {
	p.x *= factor
	p.y *= factor
}

// Returning a pointer to freshly allocated memory: new(T) allocates one
// zeroed T from context.allocator and gives you the ^T.
make_point :: proc(x, y: int) -> ^Point {
	p := new(Point)
	p.x = x
	p.y = y
	return p
}

main :: proc() {
	n := 10
	p := &n          // & takes the address of a value
	fmt.println("through p:", p^)
	p^ = 20          // ^ dereferences: reads and writes the target
	fmt.println("n is now:", n)

	// Pointers can be nil, and the zero value of a pointer is nil.
	nothing: ^int
	fmt.println("uninitialised pointer is nil:", nothing == nil)

	// Struct fields are reached through a pointer without ^.
	pt := Point{3, 4}
	pp := &pt
	pp.x = 30
	fmt.println("pt after pp.x:", pt)
	scale(pp, 2)
	fmt.println("scaled:", pt)

	// new allocates; free releases back to the allocator that made it.
	heap := make_point(1, 2)
	defer free(heap)
	fmt.println("heap point:", heap^, "| through pointer:", heap.x)

	// A pointer to a pointer: ^^Point. One ^ reaches the ^Point, and
	// the field through it is reached without a second caret.
	ppp := &pp
	fmt.println("pointed to:", ppp^^, "x via double pointer:", ppp^.x)

	// Stack addresses are fine while they are live; never return one.
	local := 5
	lp := &local
	fmt.println("local through pointer:", lp^)
}
