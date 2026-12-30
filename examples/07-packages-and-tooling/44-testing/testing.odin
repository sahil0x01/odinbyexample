package main

import "core:testing"

// The procedure under test: a pure function with three outcomes.
classify :: proc(n: int) -> string {
	switch {
	case n < 0: return "negative"
	case n == 0: return "zero"
	case:       return "positive"
	}
}

// A test is a procedure that takes one ^testing.T parameter and has
// the @(test) attribute. `odin test` finds and runs every one.
@(test)
classify_table :: proc(t: ^testing.T) {
	cases := []struct {
		input: int,
		want:  string,
	}{
		{-3, "negative"},
		{0, "zero"},
		{7, "positive"},
	}
	for c in cases {
		// expect_value compares and prints both sides on failure.
		testing.expect_value(t, classify(c.input), c.want)
	}
}

@(test)
specific_messages :: proc(t: ^testing.T) {
	input := -1
	got := classify(input)
	testing.expect(t, got == "negative")
	testing.expectf(t, len(got) > 3, "classify(%d) = %q, want a longer word", input, got)
}

// This one is left failing on purpose, so the output can show what a
// failure looks like and what the exit status is.
@(test)
deliberate_failure :: proc(t: ^testing.T) {
	testing.expectf(t, classify(0) == "positive", "classify(0) should have been positive")
}

main :: proc() {} // required for `odin build`; `odin test` runs the tests
