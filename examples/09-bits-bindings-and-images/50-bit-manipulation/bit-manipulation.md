---
title: Bit manipulation
slug: bit-manipulation
chapter: bits-bindings-and-images
order: 1
run: odin run bit-manipulation.odin -file
gotcha: "`endian.put_unsigned` and `get_unsigned` take the size in bits (`32`, not `4`), and the shipped `core:math/bits` has `rotate_left8/16/32/64` and `rotate_left`/`rotate_right` for `uint`, not the `rotl32`/`rotr32` names from older releases."
glossary: [bitwise, endianness, transmute]
related: [bit-fields-and-bit-sets, bit-manipulation]
odin: dev-2026-12
---

Bits move through Odin in three ways: the bitwise operators on integers, the helpers in `core:math/bits`, and the byte-order functions in `core:encoding/endian` for data that leaves the machine. `transmute` is the escape hatch that shows the raw bytes of any value. This program exercises all four.

<!-- code: bit-manipulation.odin -->
<!-- output: output.txt -->

The operators are the C ones: `&` masks, `|` sets, `&~` clears, `~` flips on the right-hand side of a compound assignment (Odin does not use `^` for XOR; that is `~`). `flags & (1 << 2) != 0` tests a bit, `flags |= 1 << 0` sets it, `flags &~= 1 << 3` clears it and `flags ~= 1 << 7` toggles it. The `%08b` verb prints the byte as binary so the effect is visible.

`core:math/bits` supplies the operations CPUs have instructions for. `rotate_left32(x, 8)` moves the top byte to the bottom without losing anything (rotating left by 24 is rotating right by 8). `count_ones` is the popcount, and `leading_zeros` / `trailing_zeros` find the position of the first set bit from each end — the basis for bit-scans and priority queues.

`endian.put_unsigned(wire[:], .Big, 0x12345678, 32)` writes a 32-bit value big-endian into four bytes, and `get_unsigned` reads it back with the same order. The last argument is the width in bits, so `32` fills all four bytes; `endian.PLATFORM_BYTE_ORDER` is the native order. `transmute([4]u8)u32(0x41424344)` reinterprets the bits of one type as another without conversion — the same 4 bytes as ASCII `DCBA` on a little-endian machine, and the exact IEEE-754 bits of a `f32` when given `f32(1.0)`.
