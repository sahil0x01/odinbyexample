package main

import "core:fmt"
import "core:strconv"

// or_return works when the trailing result is a bool or an error:
// if it is false (or non-nil), the procedure returns immediately with
// the values it collected so far.
parse_pair :: proc(a_text, b_text: string) -> (sum: int, ok: bool) {
	a, a_ok := strconv.parse_int(a_text)
	if !a_ok { return 0, false }
	b, b_ok := strconv.parse_int(b_text)
	if !b_ok { return 0, false }
	return a + b, true
}

// The same thing with or_return: the ok of each call is checked and
// the failure propagates. The outer procedure's results must be named
// and end in a compatible result.
sum_all :: proc(texts: []string) -> (total: int, ok: bool) {
	for text in texts {
		n := strconv.parse_int(text) or_return
		total += n
	}
	return total, true
}

// An explicit error type works the same way.
Failure :: enum { Empty, Negative }

first_positive :: proc(values: []int) -> (result: int, err: Failure) {
	for v in values {
		if v > 0 {
			result = v
			return
		}
	}
	return 0, .Empty
}

double_first :: proc(values: []int) -> (result: int, err: Failure) {
	first := first_positive(values) or_return
	result = first * 2
	return
}

main :: proc() {
	fmt.println("manual:", parse_pair("20", "22"), "| bad:", parse_pair("20", "x"))
	fmt.println("or_return:", sum_all([]string{"1", "2", "3"}))
	fmt.println("or_return stops at the first failure:", sum_all([]string{"1", "x", "3"}))

	fmt.println("error enum:", double_first([]int{-3, 4, 5}), "| none positive:", double_first([]int{-1}))

	// or_return is not a macro and cannot swallow a failure silently:
	// the compiler checks that the error types match.
}
