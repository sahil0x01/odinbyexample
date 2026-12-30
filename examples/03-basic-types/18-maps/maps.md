---
title: Maps
slug: maps
chapter: basic-types
order: 7
run: odin run maps.odin -file
gotcha: "Map iteration order is deliberately randomised on every run, so a `for k, v in m` loop prints a different order each time; collect the keys and sort them when output must be stable, and never rely on insertion order."
glossary: [map, hash-table]
related: [slices, dynamic-arrays]
odin: dev-2026-12
---

A `map[K]V` is a hash table from keys to values. Its zero value is empty but unusable until `make` or a map literal gives it a table, and like every heap object it is freed with `delete`. This program covers the lookup forms, deletion, deterministic iteration, and a map of dynamic arrays.

<!-- code: maps.odin -->
<!-- output: output.txt -->

`ages["ada"] = 36` inserts. Reading a key that is not there is not an error: it returns the zero value of `V` (`0` for an `int`, `""` for a `string`), so the one-value form cannot tell "missing" from "present and zero". Use `v, ok := ages[k]` when that matters, or `k in ages` when only membership matters. `delete_key(&ages, k)` removes an entry and keeps the table; `delete(ages)` frees the whole thing.

The `for k in ages` loop visits every key, but in a different order on every execution, by design, so that code cannot come to depend on hash order. The example copies the keys into a dynamic array and calls `slice.sort` to get a stable listing. The same applies to printing a map directly.

A map can hold any value type, including another map or a dynamic array. The word-counting section shows the pattern for a map of dynamic arrays: look up the list with the two-value form, create it with `make` when it is missing, append, and store it back. Odin's `map` literal syntax is `{"k" = v}` with `=`, and it needs `#+feature dynamic-literals` at the top of the file because the literal allocates.
