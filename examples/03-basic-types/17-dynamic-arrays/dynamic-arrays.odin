#+feature dynamic-literals

package main

import "core:fmt"

main :: proc() {
	// An empty dynamic array with no backing store yet. append grows
	// it through context.allocator.
	names: [dynamic]string
	defer delete(names)

	for name in ([]string{"ada", "grace", "linus"}) {
		append(&names, name)
	}
	fmt.println("names:", names, "len:", len(names), "cap:", cap(names))

	// append takes any number of values, and ..splices another slice.
	append(&names, "ken")
	append(&names, ..[]string{"brian", "dennis"})
	fmt.println("after appends:", len(names), "cap:", cap(names))

	// pop removes and returns the last element; the array is not
	// resized on the heap until you ask.
	last := pop(&names)
	fmt.println("popped:", last, "len:", len(names))

	// ordered_remove keeps the order; unordered_remove is O(1) and
	// swaps the last element into the gap.
	ordered_remove(&names, 0)
	fmt.println("after ordered_remove(0):", names)
	unordered_remove(&names, 0)
	fmt.println("after unordered_remove(0):", names)

	// The literal form needs the dynamic-literals feature, because it
	// allocates. The feature directive goes at the top of the file.
	nums := [dynamic]int{1, 2, 3}
	defer delete(nums)
	fmt.println(nums)

	// clear keeps capacity and sets the length to zero.
	clear(&names)
	fmt.println("cleared:", len(names), "cap:", cap(names))

	// A dynamic array is also a slice: pass it where []T is expected.
	print_all(names[:])
}

print_all :: proc(values: []string) {
	fmt.println("passing", len(values), "values")
}
