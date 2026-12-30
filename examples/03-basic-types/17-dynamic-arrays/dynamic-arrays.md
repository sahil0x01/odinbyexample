---
title: Dynamic arrays
slug: dynamic-arrays
chapter: basic-types
order: 6
run: odin run dynamic-arrays.odin -file
gotcha: "A dynamic literal such as `[dynamic]int{1, 2, 3}` is a compile error unless the file starts with `#+feature dynamic-literals`, because the literal allocates from `context.allocator`; and `append(&a, x)` takes a pointer, so `append(a, x)` fails with `expected '^[dynamic]int', found '[dynamic]int', pass '&d'`."
glossary: [dynamic-array, allocator]
related: [slices, arrays]
odin: dev-2026-12
---

A dynamic array `[dynamic]T` is a slice that owns its backing store, remembers its capacity, and grows on `append`. It is the workhorse collection. This program covers appending, popping, removing, clearing, and passing the result as a plain slice.

<!-- code: dynamic-arrays.odin -->
<!-- output: output.txt -->

The zero value `names: [dynamic]string` is usable: it has no allocation and `len` 0, and the first `append` grows the buffer. Each `append` takes a pointer to the array (`&names`), a value, and any number of further values or a `..other_slice` splice. Growth doubles capacity, which is why the printout shows 8 slots after three appends and still 8 after three more.

`pop` removes the last element and returns it. `ordered_remove(&a, i)` shifts the tail left to keep order, while `unordered_remove(&a, i)` moves the last element into the hole, which is what you want when order does not matter. `clear` sets the length to zero but keeps the memory for reuse, and `delete(names)` frees the buffer; a dynamic array allocated from the heap must be deleted or it leaks.

When a function only needs to read elements, take a slice. `names[:]` is the whole array as a `[]string`, so `print_all` accepts arrays, slices, and subranges alike. The `#+feature dynamic-literals` directive at the top of the file enables `[dynamic]int{1, 2, 3}`; the literal allocates immediately, so it needs a context to allocate from.
