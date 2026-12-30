package main

import "core:fmt"
import "core:strconv"

// A Maybe(T) holds a T or nothing. It is a union of T and nil, so .?
// unwraps it and a two-value form reports whether there is a value.
lookup :: proc(settings: map[string]string, key: string) -> Maybe(string) {
	value, ok := settings[key]
	if !ok {
		return nil
	}
	return value
}

main :: proc() {
	settings := make(map[string]string)
	defer delete(settings)
	settings["host"] = "localhost"
	settings["port"] = "8080"

	// or_else gives a default when the trailing ok is false.
	host := settings["host"] or_else "127.0.0.1"
	port := settings["missing"] or_else "0000"
	fmt.println("host:", host, "| missing port:", port)

	// or_else also works with plain (value, ok) pairs and errors.
	n := strconv.parse_int("42") or_else -1
	bad := strconv.parse_int("forty-two") or_else -1
	fmt.println("parsed:", n, "| unparseable:", bad)

	// or_else can be a block that builds the fallback. It runs only
	// when the value is absent.
	default_label :: proc() -> string {
		fmt.println("  (building fallback)")
		return "unnamed"
	}
	fmt.println("label:", settings["label"] or_else default_label())

	// Maybe: a function that may have nothing to return.
	found := lookup(settings, "host")
	fmt.println("host found:", found.?)
	missing := lookup(settings, "tls")
	fmt.println("tls is nil:", missing == nil)

	// The two-value form unwraps without panicking.
	if tls, ok := lookup(settings, "tls").?; ok {
		fmt.println("tls:", tls)
	} else {
		fmt.println("tls not set")
	}

	// Unwrapping nil with .? panics, which is the point of the check.
	fmt.println("has value:", found != nil)
}
