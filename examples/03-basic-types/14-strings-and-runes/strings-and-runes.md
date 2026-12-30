---
title: Strings and runes
slug: strings-and-runes
chapter: basic-types
order: 3
run: odin run strings-and-runes.odin -file
gotcha: "`s[i]` is a byte, `len(s)` is a byte count, and a rune loop yields the rune and its byte offset, so anything that needs characters must go through `core:unicode/utf8` or a `for r in s` loop, never indexing."
glossary: [utf8, rune]
related: [formatting, booleans]
odin: dev-2026-12
---

A `string` in Odin is an immutable slice of UTF-8 bytes, and a `rune` is one Unicode code point. This program shows the difference, how to walk a string character by character, and the handful of `core:strings` and `core:unicode/utf8` procedures you will reach for first.

<!-- code: strings-and-runes.odin -->
<!-- output: output.txt -->

`len(text)` is 14 for `"héllo, 世界"` because that is how many bytes the UTF-8 takes; `utf8.rune_count_in_string` returns the 9 characters. `text[2]` is the second byte of `é`, `0xa9`, and printing `text[1:3]` reassembles the character because a slice of a string is still a string. To go the other way, `utf8.encode_rune` returns a `[4]u8` array and how many of its bytes are the encoding, while `utf8.string_to_runes` allocates a `[]rune` you own and must free.

`for r, offset in text` is the loop to remember. It decodes one code point per iteration and tells you where it started in bytes, which is what you want for slicing. Indexing the string in that loop would still be byte indexing.

`core:strings` contains the usual helpers, and the ones that build a new string take an allocator as their last argument: the result is your memory to `delete`. When you are assembling a string from many pieces, use `strings.Builder` as the example does; it grows a single buffer and hands back the result with `strings.to_string`. Backtick strings are raw (no escapes), double-quoted strings interpret `\n`, `\t` and friends. One more rule: `+` joins two strings only when both are compile-time constants, so a runtime join goes through `fmt.tprintf`, `strings.concatenate`, or the builder.
