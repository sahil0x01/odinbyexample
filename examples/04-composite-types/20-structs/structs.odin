package main

import "core:fmt"

Person :: struct {
	name: string,
	age:  int,
}

// Fields of the same type can share a line. The zero value of a struct
// is every field at its own zero value.
Point :: struct {
	x, y: int,
}

// #packed removes the padding the compiler would insert between fields.
// The un-packed struct is 24 bytes here; the packed one is 5.
Packed :: struct #packed {
	kind: u8,
	code: u32,
}

// using promotes another struct's fields into this one.
Employee :: struct {
	using person: Person,
	role:         string,
}

main :: proc() {
	// Named fields, positional fields, and a literal that sets some.
	ada := Person{name = "Ada", age = 36}
	grace := Person{"Grace", 45}
	empty := Person{}
	fmt.println("named:", ada, "| positional:", grace, "| zero:", empty)

	// Fields are read and written with a dot.
	ada.age += 1
	fmt.println("ada:", ada.name, ada.age)

	// A struct is a value: assigning it copies every field.
	backup := ada
	backup.age = 99
	fmt.println("original:", ada.age, "copy:", backup.age)

	// A pointer reaches the same struct, and field access goes
	// through the pointer without an explicit dereference.
	ptr := &ada
	ptr.age = 40
	fmt.println("through pointer:", ada.age)

	// size_of and offset_of show the memory layout, padding included.
	p := Packed{kind = 7, code = 1000}
	fmt.println("Person:", size_of(Person), "bytes | Packed:", size_of(Packed), "bytes")
	fmt.println("offset of age:", offset_of(Person, age), "| offset of code:", offset_of(Packed, code))
	fmt.println("packed value:", p.kind, p.code)

	// Promoted fields are reached as if they were declared here.
	e := Employee{person = Person{"Linus", 30}, role = "maintainer"}
	fmt.println("employee:", e.name, e.age, e.role, "| explicit:", e.person.name)
}
