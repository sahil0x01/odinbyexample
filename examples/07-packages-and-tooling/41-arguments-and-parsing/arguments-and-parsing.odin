package main

import "core:flags"
import "core:fmt"
import "core:os"
import "core:strconv"

// Flags are ordinary struct fields. Their names become the flag names
// (underscores turn into dashes), and the tags add the extras.
Options :: struct {
	verbose: bool,
	output:  string,
	level:   int `usage:"Optimisation level."`,
	input:   string `args:"pos=0"`,
}

main :: proc() {
	// os.args is the command line: [0] is the program, [1:] its
	// arguments. Under `odin run file.odin -file` the program name is
	// the file's stem.
	fmt.println("program:", os.args[0], "| extra args:", len(os.args) - 1)

	// strconv turns text into numbers; every parser returns the value
	// and an ok flag.
	n, ok := strconv.parse_int("2048")
	hex, _ := strconv.parse_int("0x10")
	f, _ := strconv.parse_f64("2.5")
	flag, _ := strconv.parse_bool("true")
	fmt.println("int:", n, ok, "| hex:", hex, "| float:", f, "| bool:", flag)
	fmt.println("bad int:", strconv.parse_int("12x"))

	// core:flags fills a struct from a []string in the compiler's own
	// flag style: -verbose, -flag:value or -flag=value, positionals
	// by pos=N. A real program passes os.args[1:]; the slice is fixed
	// here so the output does not change between runs.
	opts: Options
	err := flags.parse(&opts, []string{"-verbose", "-output:out.txt", "-level:3", "main.odin"})
	fmt.println("parse error:", err)
	fmt.println("verbose:", opts.verbose, "| output:", opts.output, "| level:", opts.level, "| input:", opts.input)

	// flags.parse_or_exit prints usage and exits on a bad command line.
	// write_usage prints the same help text to a file.
}
