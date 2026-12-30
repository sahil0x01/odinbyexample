---
title: Mutexes and atomics
slug: mutexes-and-atomics
chapter: concurrency
order: 3
run: odin run mutexes-and-atomics.odin -file
gotcha: "There is no `core:sync/atomic` package in this release (the import fails with `Path does not exist`): the atomics are `sync.atomic_add`, `sync.atomic_load`, `sync.atomic_store`, `sync.atomic_compare_exchange_strong` and friends in `core:sync` itself; and compare-exchange takes the expected value, not a pointer, returning the old value so success is `old == expected`."
glossary: [mutex, atomic]
related: [wait-groups, threads]
odin: dev-2026-12
---

Four threads, each adding one to a shared counter ten thousand times, is the classic race: `total += 1` is a read, an add and a write, and two threads can interleave between them. `sync.Mutex` makes the whole read-modify-write one step. `sync.atomic_*` does the same for a single word without a lock, and adds the compare-and-swap that one-time claims are built from.

<!-- code: mutexes-and-atomics.odin -->
<!-- output: output.txt -->

`sync.mutex_lock(&s.mu)` and `sync.mutex_unlock(&s.mu)` bracket the update to `mutex_total` with a `defer`-style pair; the example keeps them explicit so the critical section is visible. The `mu` field is a `sync.Mutex` value, zero-initialised by the `Shared` struct literal, and it must not be copied after first use. Borrowing the mutex without an unlock on every path deadlocks the next thread, which is why real code usually wraps the pair in a small procedure with `defer sync.mutex_unlock(&m)`.

`sync.atomic_add(&s.atomic_total, 1)` both adds and returns the previous value in one atomic instruction, so no lock is needed and the total is still exactly 40000. Use atomics for one independent word (a counter, a flag, a pointer); use a mutex when an update reads and writes several fields together.

`sync.atomic_compare_exchange_strong(&s.claim, 0, wd.id)` is the claim: it writes the worker's id only if the value is still 0, and returns what it found. The single worker that sees 0 has won, and adds one to `claims`. Every other worker sees an id and does nothing. That is the shape of every "only one of you should do this" primitive, from initialising a lazy object to taking a work item.
