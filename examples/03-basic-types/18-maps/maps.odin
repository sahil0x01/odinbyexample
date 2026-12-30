#+feature dynamic-literals

package main

import "core:fmt"
import "core:slice"

main :: proc() {
	// A map is a hash table: map[Key]Value. The zero value is not
	// usable; make it, and delete it when done.
	ages := make(map[string]int)
	defer delete(ages)

	ages["ada"] = 36
	ages["grace"] = 45
	fmt.println("ada is", ages["ada"], "| unknown gives zero:", ages["nobody"], "| len:", len(ages))

	// The two-value form tells you whether the key exists.
	age, found := ages["grace"]
	fmt.println("grace:", age, found)
	missing, ok := ages["linus"]
	fmt.println("linus before insert:", missing, ok)

	// in tests membership, delete_key removes, and a missing key is
	// simply not there.
	ages["linus"] = 55
	fmt.println("linus in ages:", "linus" in ages)
	delete_key(&ages, "ada")
	_, found = ages["ada"]
	fmt.println("after delete_key, len:", len(ages), "ada present:", found)

	// Iteration order is randomised; sort the keys when order matters.
	keys := make([dynamic]string)
	defer delete(keys)
	for k in ages {
		append(&keys, k)
	}
	slice.sort(keys[:])
	fmt.println("keys in order:", keys)

	// A map literal is a dynamic literal too: enable the feature and
	// the literal allocates through the current allocator.
	m := map[string]string{"host" = "localhost", "port" = "8080"}
	defer delete(m)
	fmt.println("endpoint:", fmt.tprintf("%s:%s", m["host"], m["port"]))

	// Nested maps group values by a key: count words by first letter.
	by_letter := make(map[rune][dynamic]string)
	defer delete(by_letter)
	for word in ([]string{"apple", "apricot", "banana"}) {
		first := rune(word[0])
		list, present := by_letter[first]
		if !present {
			list = make([dynamic]string)
		}
		append(&list, word)
		by_letter[first] = list
	}
	fmt.println("by letter:", by_letter['a'], by_letter['b'])
}
