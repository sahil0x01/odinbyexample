---
title: Bit fields and bit sets
slug: bit-fields-and-bit-sets
chapter: composite-types
order: 4
run: odin run bit-fields-and-bit-sets.odin -file
gotcha: "A `bit_field` is not a `bit_set`: its fields are named members with a width in bits (`read: bool | 1`) and you use them like struct fields, while a `bit_set[T]` is a set of enum members with `in`, `|`, `&`, `&~` and `card`; mixing the two up is the usual first mistake."
glossary: [bit-field, bit-set]
related: [enumerations, bit-manipulation]
odin: dev-2026-12
---

Two Odin types deal in bits. A `bit_field` is a record whose named fields occupy a chosen number of bits in one integer, for packed hardware registers and file headers. A `bit_set[T]` is a set of an enum's members held as one bit each, for permission flags and option masks. This program shows both.

<!-- code: bit-fields-and-bit-sets.odin -->
<!-- output: output.txt -->

`Flags` has a `u8` backing type and five named fields totalling eight bits: three one-bit booleans, a two-bit `level`, and three reserved bits. You build it with field names, read and write fields like a struct, and `size_of(Flags)` is 1 because the whole thing is one byte. Widths may be constant expressions and must fit the backing type; a backing type can also be an array of integers when you need more than 64 bits.

`Perms` is a `bit_set[Permission]` with a bit for each of Read, Write and Execute. The operators are set operations: `|` union, `&` intersection, `&~` difference, `~` complement, `+=` and `&~=` add and remove. `.Write in p` asks membership, `card(p)` counts the members, and `for perm in p` visits them in enum order. Printing shows the member names rather than a number, which makes it good for debugging.

The empty set is `{}` and the zero value of a bit_set, so `empty == {}` is true. A bit_set is small and cheap enough to pass by value, and comparison of two sets works with `==`. Because it is tied to an enum, adding a member to `Permission` extends the set type automatically, up to the size of its backing integer.
