---
title: "#soa arrays"
slug: soa-arrays
chapter: memory-and-context
order: 6
run: odin run soa-arrays.odin -file
gotcha: "A `#soa[]Vec2` slice and a `[]Vec2` slice are different types with different layouts, so passing `points[:]` to a procedure that takes `[]Vec2` fails with `Cannot assign value ... of type '#soa[]Vec2' to '[]Vec2'`; take `#soa[]T` in the signature or iterate."
glossary: [soa, data-oriented-design]
related: [arrays, simd-vectors]
odin: dev-2026-12
---

A struct-of-arrays (SOA) layout stores one slice per field instead of one struct after another. `#soa[dynamic]T` and `#soa[]T` give you that layout while keeping the syntax of an array of `T`: index it, iterate it, read `p.x`. The point is cache behaviour and vectorisation: every `x` sits next to the next `x`.

<!-- code: soa-arrays.odin -->
<!-- output: output.txt -->

`points: #soa[dynamic]Vec2` looks like a dynamic array of `Vec2` at the use site, but its memory is two parallel `[dynamic]f32` slices. `points.x[:]` and `points.y[:]` are the underlying slices, so `points.y[1]` is the y of the second point and the whole `y` column is contiguous. `append_soa` appends; `append` and `delete_soa` also accept a `#soa[dynamic]T` here. A `for &p in points` loop binds `p` to a temporary struct with the fields of the current index, so `p.y *= 2` writes back into the y slice.

`line: #soa[3]Vec2` is the fixed-length form, with length in the type just like `[3]Vec2`; its `size_of` is still 24 bytes (three `x` and three `y`), but the y of index 0 lives 12 bytes in. `soa_zip(x = xs, y = ys)` is the reverse trick: it presents separate slices as one soa value to iterate over, without copying or allocating, which is how existing parallel arrays get the struct view back.

The one rule that bites is that `#soa[]T` is a distinct slice type. A procedure that means to accept either should be written against `#soa[]T` (which also takes a plain `#soa[dynamic]T` slice), and a procedure that takes `[]T` needs a real array of structs. Use `#soa` where a hot loop reads one or two fields of many elements and the profiler agrees; the syntax is otherwise identical.
