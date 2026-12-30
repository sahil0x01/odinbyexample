package main

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"

main :: proc() {
	// Write a file: the data slice goes in, an os.Error comes out
	// (nil means success). Nothing is kept, so no allocator is needed.
	dir, _ := os.temp_dir(context.allocator)
	defer delete(dir)
	path, _ := filepath.join({dir, "odinbyexample-files.txt"}, context.allocator)
	defer delete(path)
	defer os.remove(path)

	data := "first line\nsecond line\n"
	fmt.println("write error:", os.write_entire_file(path, transmute([]byte)data))

	// Read it back: the caller passes the allocator and owns the bytes.
	content, rerr := os.read_entire_file_from_path(path, context.allocator)
	defer delete(content)
	fmt.println("read error:", rerr, "| bytes:", len(content), "| same as written:", string(content) == data)

	lines := strings.split(string(content), "\n")
	defer delete(lines)
	fmt.println("lines:", len(lines), "| first:", lines[0])

	// filepath works on strings and does not touch the disk.
	joined, _ := filepath.join({"var", "log", "app.log"}, context.allocator)
	defer delete(joined)
	fmt.println("join:", joined, "| base:", filepath.base("/var/log/app.log"),
		"| ext:", filepath.ext("/var/log/app.log"), "| dir:", filepath.dir("/var/log/app.log"))
	fmt.println("is_abs:", filepath.is_abs("/tmp"), filepath.is_abs("tmp"))

	// abs resolves against the working directory (and follows symlinks,
	// so it needs the path to exist). The result is machine-specific;
	// only the fact that it is absolute is portable enough to print.
	abs, aerr := filepath.abs(".", context.allocator)
	defer delete(abs)
	fmt.println("abs succeeded:", aerr == nil, "| is absolute:", filepath.is_abs(abs))
}
