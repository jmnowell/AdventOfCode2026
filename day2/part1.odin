package main

import "core:unicode"
import "core:fmt"
import "core:slice"
import "core:strings"
import "core:strconv"
import "../helpers"
import "core:testing"

Navigation :: struct {
	waypoints: string,
	current_point: rune,
	waypoints_len: int,
	current_point_index: int,
	total_steps_taken: int
}

nav_init :: proc(nav: ^Navigation, waypoints: string, starting_point: rune, starting_steps : int = 0) -> bool {
	if len(waypoints) == 0 do return false
	if nav == nil do return false
	nav.waypoints = strings.to_upper(strings.clone(waypoints))
	nav.waypoints_len = len(nav.waypoints)
	nav.current_point = unicode.to_upper(starting_point)
	nav.current_point_index = -1
	nav.total_steps_taken = starting_steps

	// find the index of the current starting_point
	for p, index in nav.waypoints {
		if p == nav.current_point {
			nav.current_point_index = index
		}
	}

	if nav.current_point_index == -1 do return false
	return true
}

nav_destroy :: proc(nav: ^Navigation) {
	delete(nav.waypoints)
}

nav_next_point :: proc(nav: ^Navigation, next: rune) -> bool {
	if nav == nil do return false
	next_upper := unicode.to_upper(next)
	if !strings.contains_rune(nav.waypoints, next_upper) do return false

	// We are at the current spot, but the rules say we need to
	// move forward.  In this case, we add the length to the
	// total steps and return early
	if nav.current_point == next_upper {
		nav.total_steps_taken += nav.waypoints_len
		return true
	}

	// we have a rune that is in the set and we need
	// to advance to a different waypoint
	for i: int = 0; i < nav.waypoints_len; i += 1 {
		// advance to the next index
		nav.current_point_index += 1
		nav.total_steps_taken += 1

		// handle end of string
		if (nav.current_point_index >= nav.waypoints_len) do nav.current_point_index = 0
		nav.current_point = rune(nav.waypoints[nav.current_point_index])
		if nav.current_point == next_upper do break
	}
	return true
}

main :: proc() {
	nav: Navigation
	if !nav_init(&nav, "roygbv", 'r') {
		fmt.eprintfln("Could not create nav map. Aborting")
		return
	}
	defer nav_destroy(&nav)

	reader: helpers.AOCFileReader
	reader_open_err := helpers.reader_init(&reader, "part1_input.txt", 1, true)
	if  reader_open_err != helpers.AOC_File_Error.None {
		fmt.eprintfln("Could not open file reader. Aborting")
		return
	}
	defer helpers.reader_destroy(&reader)

	for {
		r, err := helpers.reader_read_next_rune(&reader)
		if err == .EOF || unicode.is_space(r) do break
		if err == .Scan_Failed {
			fmt.eprintfln("Error scanning the file %s. Aborting", "part1_input.txt")
			return
		}

		// valid rune do the thing
		if !nav_next_point(&nav, r) {
			fmt.eprintfln("Error navigating.  Aborting")
			return
		}
	}

	fmt.printfln("Total distance traveled: %d", nav.total_steps_taken)
}

// unit tests, based on provided values in puzzle
@(test)
navigate_roygbv :: proc(t: ^testing.T) {
	nav: Navigation
	if !nav_init(&nav, "roygbv", 'r') {
		fmt.eprintfln("Could not create nav map. Aborting")
		return
	}
	defer nav_destroy(&nav)

	test_path: string = "roygbv" // expected value: 11
	for p in test_path {
		if !nav_next_point(&nav, p) {
			fmt.eprintfln("Error navigating.  Aborting")
			return
		}
	}

	testing.expect_value(t, 11, nav.total_steps_taken)
}

@(test)
navigate_vbgyor :: proc(t: ^testing.T) {
	nav: Navigation
	if !nav_init(&nav, "roygbv", 'r') {
		fmt.eprintfln("Could not create nav map. Aborting")
		return
	}
	defer nav_destroy(&nav)

	test_path: string = "vbgyor" // expected value: 30

	for p in test_path {
		if !nav_next_point(&nav, p) {
			fmt.eprintfln("Error navigating.  Aborting")
			return
		}
	}

	testing.expect_value(t, 30, nav.total_steps_taken)
}

@(test)
navigate_vvvvv :: proc(t: ^testing.T) {
	nav: Navigation
	if !nav_init(&nav, "roygbv", 'r') {
		fmt.eprintfln("Could not create nav map. Aborting")
		return
	}
	defer nav_destroy(&nav)

	test_path: string = "vvvvvv" // expected value: 30

	for p in test_path {
		if !nav_next_point(&nav, p) {
			fmt.eprintfln("Error navigating.  Aborting")
			return
		}
	}

	testing.expect_value(t, 35, nav.total_steps_taken)
}
