package main

import "core:fmt"
import "core:time"

// The work being measured: a simple pass over a slice.
sum_slice :: proc(values: []int) -> int {
	total := 0
	for v in values {
		total += v
	}
	return total
}

main :: proc() {
	values := make([]int, 1_000_000)
	defer delete(values)
	for i in 0..<len(values) {
		values[i] = i
	}

	// Warm up first: the first pass touches memory that is not in
	// cache yet and runs before the allocator has settled. Timing it
	// would flatter the result.
	_ = sum_slice(values)

	// time.Stopwatch measures wall time between start and stop.
	sw: time.Stopwatch
	time.stopwatch_start(&sw)
	reps := 10
	total := 0
	for _ in 0..<reps {
		total = sum_slice(values)
	}
	time.stopwatch_stop(&sw)

	elapsed := time.stopwatch_duration(sw)
	fmt.println("sum:", total)
	fmt.println("10 passes:", elapsed, "| per pass:", elapsed / time.Duration(reps))
	fmt.println("nanoseconds per element:", time.duration_nanoseconds(elapsed) / i64(reps * len(values)))

	// time.now and time.since do the same without the stopwatch:
	// start := time.now(); ...; elapsed := time.since(start).
	// Duration is an i64 count of nanoseconds; the duration_*
	// procedures convert it to other units.
	fmt.println("milliseconds:", time.duration_milliseconds(elapsed), "| positive:", time.duration_nanoseconds(elapsed) > 0)
}
