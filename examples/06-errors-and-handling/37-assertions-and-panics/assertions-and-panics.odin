package main

import "base:runtime"
import "core:fmt"
import "core:os"

// assert stops the program when a condition that should never be
// false is false. In a default build it reports the file and line;
// -disable-assert removes the check entirely (see the gotcha).
average :: proc(values: []int) -> f64 {
	assert(len(values) > 0, "average of an empty slice")
	total := 0
	for v in values {
		total += v
	}
	return f64(total) / f64(len(values))
}

// unreachable promises the compiler that a point cannot be reached.
// If it is, the program traps; in exchange the branch types as never.
kind_of :: proc(code: int) -> string {
	switch code {
	case 0: return "zero"
	case 1: return "one"
	}
	unreachable()
}

// Every assertion and panic goes through context.assertion_failure_proc.
// Replacing it controls the report and the exit code; this one keeps
// the message and drops the source location, so the output is stable.
report :: proc(prefix, message: string, loc: runtime.Source_Code_Location) -> ! {
	fmt.printfln("%s: %s (line %d)", prefix, message, loc.line)
	os.exit(42)
}

main :: proc() {
	fmt.println("average:", average([]int{2, 4, 6}))

	// assert with the default message prints the expression itself.
	assert(average([]int{5}) == 5.0)

	// ensure is the variant that is never removed by -disable-assert.
	ensure(len("odin") == 4)
	fmt.println("assert and ensure passed")

	fmt.println("kind:", kind_of(1))

	context.assertion_failure_proc = report
	fmt.println("about to panic")
	panic("this program stops here")
}
