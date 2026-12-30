package main

import "core:fmt"

main :: proc() {
	day := "sat"

	// The first matching case runs and the switch ends; no break.
	switch day {
	case "sat", "sun":
		fmt.println("weekend")
	case:
		fmt.println("weekday")
	}

	// No tag tests conditions in order; a case can be a range.
	hour := 13
	switch {
	case hour < 12:
		fmt.println("morning")
	case hour < 18:
		fmt.println("afternoon")
	case:
		fmt.println("evening")
	}
	switch hour {
	case 9..=17:
		fmt.println("business hours")
	case:
		fmt.println("outside business hours")
	}

	// fallthrough runs the next case's body without testing it.
	code := 1
	switch code {
	case 1:
		fmt.println("one")
		fallthrough
	case 2:
		fmt.println("one or two")
	}

	// switch _ in is a type switch: the cases are types.
	setting: any = 42
	switch _ in setting {
	case int:
		fmt.println("int:", setting.(int))
	case string:
		fmt.println("string:", setting.(string))
	case:
		fmt.println("something else")
	}

	// when is a compile-time switch: only one branch is built.
	when ODIN_DEBUG {
		fmt.println("built with runtime checks")
	} else {
		fmt.println("built without runtime checks")
	}
}
