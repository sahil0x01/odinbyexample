package main

import "core:fmt"

// A bit_field packs named fields into one integer. Widths are in bits
// and must fit the backing type.
Flags :: bit_field u8 {
	read:     bool | 1,
	write:    bool | 1,
	exec:     bool | 1,
	level:    u8   | 2,
	reserved: u8   | 3,
}

// The idiomatic permission set: an enum for the names, a bit_set over
// it for the values. bit_set[T] stores one bit per enum member.
Permission :: enum u8 {
	Read,
	Write,
	Execute,
}
Perms :: bit_set[Permission]

main :: proc() {
	f := Flags{read = true, level = 2}
	f.write = true
	fmt.println(f, "| read:", f.read, "level:", f.level, "| size:", size_of(Flags))

	// Set operators: | union, & intersection, &~ difference, ~ complement.
	p := Perms{.Read, .Execute}
	q := Perms{.Write}
	fmt.println("p:", p, "| q:", q, "| count:", card(p))
	fmt.println("p | q:", p | q, "| p & q:", p & q, "| p &~ q:", p &~ q)

	// in tests membership, and a one-element set adds or removes a bit.
	fmt.println("write in p:", .Write in p)
	p += {.Write}
	p &~= {.Read}
	fmt.println("after adding Write and removing Read:", p)

	// Iterating a bit_set visits its members in enum order.
	for perm in p {
		fmt.println("  has:", perm)
	}

	empty: Perms
	fmt.println("empty:", empty, "count:", card(empty), "equals {}:", empty == {})
}
