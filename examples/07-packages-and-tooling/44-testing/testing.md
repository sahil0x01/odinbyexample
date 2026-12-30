---
title: Testing
slug: testing
chapter: packages-and-tooling
order: 6
run: odin test testing.odin -file -define:ODIN_TEST_THREADS=1 -define:ODIN_TEST_RANDOM_SEED=1 2>&1
exit: 1
nondeterministic: true
gotcha: "`odin test` compiles the package itself and runs every `@(test)` procedure, and it fails the run if a test leaks: the memory tracker reports any allocation a test did not free as `+++ leak ...` even when every `expect` passed."
glossary: [testing, unit-test]
related: [assertions-and-panics, or-else]
odin: dev-2026-12
---

Odin's test runner is built into the compiler. Mark a procedure `@(test)`, give it one `^testing.T` parameter, and `odin test` builds the package and runs every such procedure, reporting each failure with the file and line. This program tests a small pure procedure, passes two tests, and leaves one failing so the output shows what a failure looks like.

<!-- code: testing.odin -->
<!-- output: output.txt -->

The output above comes from one real run: the timestamps and the duration change every time, which is why this page's output is regenerated rather than compared. The test runner writes its report to stderr, so the run command ends in `2>&1` to capture it. `-define:ODIN_TEST_THREADS=1` and `-define:ODIN_TEST_RANDOM_SEED=1` pin the thread count and seed so the rest is stable. `odin test` exits 1 when any test fails, which is what CI checks.

`testing.expect_value(t, got, want)` is the workhorse: it compares two values and prints both sides when they differ. `testing.expect(t, cond)` and `testing.expectf(t, cond, format, args...)` take a condition and an optional message. Every expectation records a failure against `t` and lets the test continue, which is why all three cases in the table test are checked; `testing.fail_now` stops the test immediately. A test file is an ordinary part of the package, so tests can call unexported procedures.

The runner also tracks memory. Every allocation a test makes is expected to be freed before it returns; a leaked string from `strings.to_upper`, for example, shows up as `+++ leak 4B @ 0x... [to_upper()]` in the test's line of the report. That is a feature: writing the test forces you to name the allocator and the `delete`. Structure tests as a table (slice of structs with `input` and `want`) as the first test does; adding a case then costs one line, and the failure message names the case.
