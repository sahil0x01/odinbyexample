package main

import "core:fmt"

main :: proc() {
	numbers := [6]int{1, 2, 3, 4, 5, 6}

	// A slice [lo:hi] shares the array's memory. lo is included and hi
	// is not.
	s := numbers[1:4]
	fmt.println("slice:", s, "len:", len(s))

	// Writing through the slice writes into the array.
	s[0] = 20
	fmt.println("array after write:", numbers)

	// A slice has len but no cap of its own: it is a pointer and a
	// length. Append to a dynamic array, not to a slice.
	fmt.println("last element:", s[len(s) - 1], "first:", s[0])

	// make([]T, n) asks the context allocator for a slice you own.
	zeros := make([]int, 3)
	defer delete(zeros)
	zeros[0] = 7
	fmt.println("made:", zeros, "len:", len(zeros))

	// raw_data returns the pointer to the first element.
	fmt.println("shares memory with numbers:", raw_data(s) == &numbers[1])

	// Copy elements with the built-in copy, which returns how many
	// were copied. It never grows the destination.
	dst := make([]int, 2)
	defer delete(dst)
	fmt.println("copied:", copy(dst, s), dst)

	// Slicing past len panics at runtime in a checked build.
	defer fmt.println("done")
	i := 6
	fmt.println("safe index:", numbers[min(i, len(numbers) - 1)])
}
