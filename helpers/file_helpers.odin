package helpers

import "core:os"
import "core:bufio"
import "core:strings"

//> DEBUG
import "core:fmt"

AOC_File_Error :: enum {
	None,
	EOF,
	Scan_Failed,
	Chunk_Size_Zero,
	Reader_Open_Failed,
}

// File Reader Def and Impl
AOCFileReader :: struct {
	file: ^os.File,
	scanner: bufio.Scanner,
	max_lines: int,
}

reader_init :: proc(reader: ^AOCFileReader, path: string, max_lines: int, allocator := context.allocator) -> AOC_File_Error {
	if max_lines == 0 do return .Chunk_Size_Zero
	reader.max_lines = max_lines
	file, err := os.open(path)
	if err != nil do return .Reader_Open_Failed
	reader.file = file
	bufio.scanner_init(&reader.scanner, os.to_reader(reader.file), allocator)
	return .None
}

reader_destroy :: proc(reader: ^AOCFileReader) {
	bufio.scanner_destroy(&reader.scanner)
	if (reader.file != nil) { os.close(reader.file)}
}

reader_read_chunk :: proc(reader: ^AOCFileReader, allocator := context.allocator) -> (lines: [dynamic]string, error: AOC_File_Error) {
	if reader == nil do return {}, .Scan_Failed
	lines = make([dynamic]string, 0, reader.max_lines, allocator)

	eof := false
	i := 0
	for !eof && i < reader.max_lines {
		if !bufio.scanner_scan(&reader.scanner) {
			eof = true
			break
		}

		line := bufio.scanner_text(&reader.scanner)
		append(&lines, strings.clone(line, allocator))
		i += 1
	}

	// check if there was some error with the scanner
	if bufio.scanner_error(&reader.scanner) != nil {
		for line in lines { delete (line, allocator) }
		delete(lines)
		return {}, .Scan_Failed
	}

	if eof do return lines, .EOF
	return lines, .None
}
