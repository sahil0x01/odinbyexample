package main

import "core:fmt"
import "core:strings"
import "core:unicode/utf8"

main :: proc() {
	text := "héllo, 世界"

	// A string is a read-only slice of bytes holding UTF-8. len counts
	// bytes, not characters.
	fmt.println("bytes:", len(text), "runes:", utf8.rune_count_in_string(text))

	// Indexing gives a byte; a loop over a string gives each rune and
	// the byte offset where it starts.
	fmt.printf("byte 2 is 0x%x, and two bytes 1..3 are %q\n", text[2], text[1:3])
	for r, offset in text {
		fmt.printf("  %c starts at byte %d\n", r, offset)
	}

	// A rune is one Unicode code point. utf8 converts between runes
	// and their UTF-8 bytes.
	encoded, n := utf8.encode_rune('é')
	fmt.println("é encodes as", encoded[:n], "and back:", utf8.rune_at_pos(string(encoded[:n]), 0))
	runes := utf8.string_to_runes("hé", context.allocator)
	defer delete(runes)
	fmt.println("runes:", runes)

	// core:strings holds the usual operations. Allocating results take
	// an allocator and must be freed by you.
	upper := strings.to_upper(text, context.allocator)
	defer delete(upper)
	fmt.println(upper)
	fmt.println("trimmed:", strings.trim_space("  padded  "), "contains:", strings.contains(text, "llo"))
	fmt.println("split:", strings.split("a,b,c", ","))
	joined := strings.join({"odin", "is"}, "+", context.allocator)
	defer delete(joined)
	fmt.println(joined, "replaced:", strings.replace_all("a-b-c", "-", "/", context.allocator))

	// Building a string in a loop is what the builder is for.
	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)
	for i in 0..<3 {
		strings.write_string(&sb, "go ")
		strings.write_int(&sb, i)
		strings.write_byte(&sb, ';')
	}
	fmt.println(strings.to_string(sb))

	// Raw strings keep backslashes; quoted strings interpret escapes.
	fmt.println(`a\nraw`, "a\ttabbed")
}
