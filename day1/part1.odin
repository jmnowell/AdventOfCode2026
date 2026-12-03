package main

import "core:fmt"
import "core:slice"
import "core:strings"
import "core:strconv"
import "../helpers"

MAX_LINES : int : 2
Entry :: struct { key: int, value: int }
entry_ascending_sort :: proc(a, b: Entry) -> bool {
	return a.value > b.value
}

entry_descending_sort :: proc(a, b: Entry) -> bool {
	return a.value < b.value
}

create_product :: proc(reader: ^helpers.AOCFileReader, asc: bool = true) -> (int, bool) {
	histogram := make(map[int]int)
	defer delete(histogram)
	sort_func: proc(a, b: Entry) -> bool
	sort_func = asc ? entry_ascending_sort : entry_descending_sort

	for {
		lines, result := helpers.reader_read_chunk(reader)
		if result == helpers.AOC_File_Error.Scan_Failed do return 0, false

		defer {
			for line in lines do delete(line)
			delete(lines)
		}

		for line in lines {
			// verify the line is actually a number
			num, ok := strconv.parse_int(strings.trim_space(line), 10)
			if !ok do return 0, false
			if num in histogram do histogram[num] += 1
			if num not_in histogram do histogram[num] = 1
		}
		if result == helpers.AOC_File_Error.EOF do break
	}

	// translate the map into a slice
	sliced_histo := make([dynamic]Entry, 0, len(histogram))
	defer delete(sliced_histo)
	for k, v in histogram do append(&sliced_histo, Entry{ k, v })
	slice.sort_by(sliced_histo[:], sort_func)

	// at least three keys for the elves!
	if len(sliced_histo) < 3 do return 0, false
	final_result := sliced_histo[0].key * sliced_histo[1].key * sliced_histo[2].key
	return final_result, true
}


main :: proc() {
	// part 1
	{
		file_reader: helpers.AOCFileReader
		error := helpers.reader_init(&file_reader, "part1_input.txt", MAX_LINES)
		if error != helpers.AOC_File_Error.None do return
		defer helpers.reader_destroy(&file_reader)

		result, ok := create_product(&file_reader)
		if !ok do fmt.eprintfln("Something went wrong with the list.")
		fmt.printfln("Gizmos, Contraptions, and Apparatuses: %d", result)
	}

	// part 2
	{
		file_reader: helpers.AOCFileReader
		error := helpers.reader_init(&file_reader, "part1_input.txt", MAX_LINES)
		if error != helpers.AOC_File_Error.None do return
		defer helpers.reader_destroy(&file_reader)

		result, ok := create_product(&file_reader, false)
		if !ok do fmt.eprintfln("Something went wrong with the list.")
		fmt.printfln("Thingamabobs, Thingamajigs, and Screw: %d", result)
	}
	return
}
