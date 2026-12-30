---
title: Benchmarking
slug: benchmarking
chapter: bits-bindings-and-images
order: 6
run: odin run benchmarking.odin -file
nondeterministic: true
gotcha: "A debug build is not a benchmark: `odin run` defaults to `-o:minimal`, so bounds checks, unused-variable checks and the rest are still on; measure with `odin run benchmarking.odin -file -o:speed`, and compare only like with like."
glossary: [benchmarking, duration]
related: [slices, simd-vectors]
odin: dev-2026-12
---

Measuring a program in Odin needs no library: `time.Stopwatch` (or `time.now` and `time.since`) reads the platform's clock, and `time.Duration` is a nanosecond count with helpers to convert and print. This program times ten passes over a million integers and prints the per-element cost. The numbers change every run; the structure around them does not.

<!-- code: benchmarking.odin -->
<!-- output: output.txt -->

The warm-up call is not decoration. The first pass over a freshly allocated slice pays for page faults and fills caches, so including it inflates the result; running one pass first leaves the timed loop measuring the code. Ten repetitions then amortise the clock's resolution and any one-off scheduling noise. Dividing the total by the number of passes and by the element count gives a figure (nanoseconds per element) that is comparable across machines and sizes in a way the raw total is not.

A `time.Duration` prints in the largest unit that fits (`34.419708ms`), and arithmetic works on it directly: `elapsed / time.Duration(reps)` is a duration. `time.duration_nanoseconds`, `duration_microseconds`, `duration_milliseconds` and `duration_seconds` convert to plain numbers when you need them. `time.now`/`time.since` give the same measurement without the stopwatch struct.

The build mode is part of the measurement. `odin run benchmarking.odin -file` uses the default `-o:minimal`; `-o:speed` enables optimisation, and only that build is worth quoting. `-o:size` and `-o:aggressive` exist too. Bounds checks are on unless you pass `-no-bounds-check` or mark a procedure with `@(no_bounds_check)` — measure with them on, then again with them off, before deciding the check is what costs you time. For real benchmarks, build a `-o:speed` binary and run it several times, or use `core:time`'s `time.benchmark` helpers; the stopwatch here shows the shape.
