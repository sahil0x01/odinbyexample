---
title: The context
slug: the-context
chapter: memory-and-context
order: 1
run: odin run the-context.odin -file
gotcha: "A procedure gets a copy of the caller's `context`, so assigning `context.allocator` inside a helper changes nothing for the caller; and the temp allocator hands out memory that the next `free_all(context.temp_allocator)` reclaims, leaving every pointer into it dangling."
glossary: [context, allocator]
related: [fixed-arena, tracking-allocator]
odin: dev-2026-12
---

Every procedure in Odin has an implicit `context` parameter that the call site fills in. It carries the allocator that `make`, `new`, `append` and most of the standard library use, a temporary scratch allocator, the logger, the assertion handler and the random generator. This program shows the two allocators you will use every day and the scope-swap pattern.

<!-- code: the-context.odin -->
<!-- output: output.txt -->

`new(int)` and `make([]int, 100)` never name an allocator: they use `context.allocator`, which starts out as the heap. `context.temp_allocator` is that same idea pointed at a scratch buffer. It is the right choice for something that only needs to live until the end of the operation, such as a formatted string, a temporary slice of keys, or a path built up from pieces. `free_all(context.temp_allocator)` reclaims everything it handed out in one call, and any pointer into it is invalid afterwards.

To redirect a region of code, save `old := context.allocator`, assign the replacement, and restore `context.allocator = old` when the region ends. A `defer` that restores it is the safe way to write it, so an early `return` cannot leave the context swapped. Everything called in between, including standard-library procedures, allocates from the replacement without changing a signature.

The last part is the rule that matters for helper procedures: the context is passed by value. `check_allocator` replaces its own copy and allocates from the temp allocator, and `main`'s allocator is untouched when it returns. Changing the allocator for a caller is done by returning an allocator or by taking a `^runtime.Context`; Odin's own allocator procedures do the latter.
