---
title: Structs
slug: structs
chapter: composite-types
order: 1
run: odin run structs.odin -file
gotcha: "A struct is a value: `backup := ada` and passing `ada` to a procedure copy every field, so a procedure that must mutate the caller's struct takes `^Person`; and field order is not free, because padding can make `struct { kind: u8, code: u32 }` 8 bytes instead of 5 unless you write `#packed`."
glossary: [struct, padding]
related: [pointers, unions]
odin: dev-2026-12
---

A struct groups named fields into one type. This program covers the literal forms, the zero value, field access through a pointer, value semantics, memory layout, and `using` for promoted fields.

<!-- code: structs.odin -->
<!-- output: output.txt -->

`Person{name = "Ada", age = 36}` sets fields by name, `Person{"Grace", 45}` sets them in declaration order, and `Person{}` gives every field its zero value. Mixing the two styles in one literal is not allowed. Printing a struct shows every field, which is convenient while learning and too verbose for output a user sees.

Assignment copies. `backup := ada` is a second `Person` with its own `name` and `age`, which is why changing `backup.age` leaves `ada` at 37. Anything bigger than a couple of machine words is usually passed as `^T` for the same reason: `ptr := &ada` makes `ptr.age = 40` write to `ada` itself, and Odin lets a pointer use `.` instead of `^` for field access. `new(Person)` allocates one from the context allocator when it must outlive the scope.

The layout prints are the reason `#packed` exists. `Person` is 24 bytes: the 16-byte string header, then the 8-byte int. An unpacked `{kind: u8, code: u32}` is 8 bytes because `code` is aligned to 4 and three bytes of padding follow `kind`; `#packed` removes that padding and the result is 5 bytes with `code` at offset 1. Packed structs may be slower to access on some targets, so reach for them for file formats and wire protocols, not by default.

`using person: Person` in `Employee` promotes `name` and `age`, so `e.name` works alongside `e.person.name`. It is composition with less typing, not inheritance: the embedded value is still a normal field.
