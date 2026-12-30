package main

import "base:runtime"
import "core:fmt"

// A custom allocator is a data pointer plus a procedure matching
// runtime.Allocator_Proc. Here the data is a buffer and an offset:
// a bump allocator in about twenty lines.
Bump :: struct { buffer: []byte, offset: int }

bump_proc :: proc(data: rawptr, mode: runtime.Allocator_Mode, size, alignment: int,
	old_memory: rawptr, old_size: int, loc := #caller_location) -> ([]byte, runtime.Allocator_Error) {
	b := cast(^Bump)data
	switch mode {
	case .Alloc, .Alloc_Non_Zeroed:
		start := (b.offset + alignment - 1) & ~(alignment - 1) // align up
		if start + size > len(b.buffer) {
			return nil, .Out_Of_Memory
		}
		b.offset = start + size
		return b.buffer[start:][:size], .None
	case .Free, .Free_All:
		b.offset = 0 // a bump allocator frees everything at once
		return nil, .None
	case .Resize, .Resize_Non_Zeroed:
		if size <= old_size {
			return (cast([^]byte)old_memory)[:size], .None
		}
		return nil, .Out_Of_Memory
	case .Query_Features, .Query_Info:
		return nil, .Mode_Not_Implemented
	}
	return nil, .Mode_Not_Implemented
}
bump_allocator :: proc(b: ^Bump) -> runtime.Allocator {
	return runtime.Allocator{procedure = bump_proc, data = b}
}

main :: proc() {
	storage: [128]byte
	b := Bump{buffer = storage[:]}
	previous := context.allocator
	defer context.allocator = previous
	context.allocator = bump_allocator(&b)

	// The rest of the program allocates through our procedure without
	// knowing it: make, append and new all go through Allocator_Proc.
	numbers := make([]int, 4)
	numbers[0] = 10
	fmt.println("numbers:", numbers, "| used:", b.offset, "of", len(storage))

	// More than the buffer holds reports Out_Of_Memory, which make
	// turns into a zero-length slice.
	huge := make([]byte, 1000)
	fmt.println("failed allocation length:", len(huge))

	// Freeing through the custom allocator rewinds our offset.
	free_all(context.allocator)
	fmt.println("after free_all, used:", b.offset)
}
