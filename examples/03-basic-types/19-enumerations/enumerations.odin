package main

import "core:fmt"

// An enum lists named constants and gives them a type. The backing
// type defaults to int; u8 here keeps each value to one byte.
Status :: enum u8 {
	Pending,  // 0, the zero value
	Active,   // 1
	Closed,   // 2
}

// Values can be set explicitly; the rest continue from there.
Priority :: enum {
	Low = 1,
	Medium,   // 2
	High,     // 3
	Urgent = 10,
}

main :: proc() {
	s := Status.Active
	fmt.println("status:", s, "underlying value:", u8(s), "size:", size_of(Status))

	// The zero value is the first member, so an unset Status is a
	// real state (Pending) rather than an error.
	unset: Status
	fmt.println("unset is Pending:", unset == .Pending)

	// .Name works wherever the type is known.
	fmt.println("compare:", s == .Active, "switch:")

	switch s {
	case .Pending:
		fmt.println("  not started")
	case .Active, .Closed:
		fmt.println("  active or closed:", s)
	}

	// enums convert to and from integers explicitly, never implicitly.
	fmt.println("next after Active:", Status(u8(Status.Active) + 1))

	// Ranging over the enum type yields every member and its index.
	for status, i in Status {
		fmt.println("member", i, "=", status, "has value", u8(status))
	}

	// A conversion can produce a value with no member behind it. There
	// is no validation, and printing it exposes that.
	odd := Priority(5)
	fmt.println("High is", Priority.High, "| 5 is", odd)

	// Index-invariant tables: an array keyed by the enum.
	labels := [Status]string{
		.Pending = "waiting",
		.Active  = "running",
		.Closed  = "done",
	}
	fmt.println("label:", labels[.Closed], "all:", labels)
}
