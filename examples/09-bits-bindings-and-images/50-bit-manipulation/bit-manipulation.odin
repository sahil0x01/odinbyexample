package main

import "core:encoding/endian"
import "core:fmt"
import "core:math/bits"

main :: proc() {
	flags: u8 = 0b0010_1100
	// Shifts and masks test, set and clear individual bits.
	fmt.printf("flags %08b | bit 2 set: %v | bit 0 set: %v\n", flags, flags & (1 << 2) != 0, flags & 1 != 0)
	flags |= 1 << 0    // set bit 0
	flags &~= 1 << 3   // clear bit 3
	flags ~= 1 << 7    // toggle bit 7
	fmt.printf("after set/clear/toggle %08b\n", flags)

	// core:math/bits: rotate, count. Rotates keep every bit; counts
	// return the number of bits meeting the condition.
	x: u32 = 0x1234_5678
	fmt.printf("rotl 8: %#x | rotr 8: %#x\n", bits.rotate_left32(x, 8), bits.rotate_left32(x, 24))
	fmt.printf("popcount: %d | leading zeros: %d | trailing zeros: %d\n", bits.count_ones(x), bits.leading_zeros(x), bits.trailing_zeros(u32(96)))

	// Bit order on the wire: big-endian bytes of a 32-bit value, and
	// back again. The N is the size in BITS, not bytes.
	wire: [4]u8
	endian.put_unsigned(wire[:], .Big, 0x12345678, 32)
	value, _ := endian.get_unsigned(wire[:], .Big, 32)
	fmt.printf("wire bytes: %x | read back: %#x\n", wire, value)

	// transmute reinterprets the bytes of a value without converting.
	// This is how a struct or float is inspected byte by byte.
	bytes := transmute([4]u8)u32(0x41424344)
	fmt.printf("transmute: %c%c%c%c | float bits: %x\n", bytes[0], bytes[1], bytes[2], bytes[3], transmute(u32)f32(1.0))
	fmt.printf("platform byte order: %v\n", endian.PLATFORM_BYTE_ORDER)
}
