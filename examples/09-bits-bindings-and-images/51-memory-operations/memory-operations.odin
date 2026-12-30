package main

import "core:fmt"
import "core:mem"

main :: proc() {
	// mem.copy works on raw pointers and a byte count. It is the tool
	// when you have memory as rawptr rather than a typed slice.
	dst: [5]int
	src := [3]int{10, 20, 30}
	mem.copy(raw_data(dst[:]), raw_data(src[:]), len(src) * size_of(int))
	fmt.println("copied elements:", dst[0], dst[1], dst[2], "| untouched:", dst[3], dst[4])

	// mem.zero clears a region: all zeros, no matter the type.
	mem.zero(&dst[1], size_of(int) * 2)
	fmt.println("after zeroing two:", dst)

	// mem.zero_slice is the typed version.
	bytes := []u8{1, 2, 3, 4, 5}
	mem.zero_slice(bytes[:3])
	fmt.println("zeroed bytes:", bytes)

	// slice_ptr turns a pointer and a length into a slice; pointer
	// arithmetic is explicit, through ptr_offset, not +.
	buf: [8]f32
	head := mem.slice_ptr(&buf[0], 4)
	tail := mem.slice_ptr(mem.ptr_offset(&buf[0], 4), 4)
	head[0] = 1
	tail[0] = 2
	fmt.println("head:", head, "| tail:", tail, "| share buf:", buf[0], buf[4])

	// new_clone makes a copy of a value on the context allocator.
	original := [2]int{7, 8}
	clone, _ := mem.new_clone(original)
	defer free(clone)
	clone[0] = 99
	fmt.println("clone:", clone^, "| original:", original)

	// mem.make_slice creates a zeroed slice without the type-specific
	// make, given an element count and a type argument.
	made, _ := mem.make_slice([]int, 3, context.allocator)
	defer delete(made)
	made[2] = 5
	fmt.println("made:", made, "| len:", len(made))
}
