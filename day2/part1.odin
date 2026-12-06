package main

import "core:rexcode/isa/mos6502/tablegen"
import "core:rexcode/isa/mos6502/tablegen/generated"
import "core:unicode"
import "core:fmt"
import "core:slice"
import "core:strings"
import "core:strconv"
import "../helpers"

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
		fmt.printfln("Going to %c.  Step Count: %d", next_upper, nav.total_steps_taken)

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

	// silly test
	test_path1: string = "roygbv"	// expected value: 11
	test_path2: string = "vbgyor"	// expected value: 30
	test_path3: string = "vvvvvv"	// expected value: 35

	for p in test_path2 {
		if !nav_next_point(&nav, p) {
			fmt.eprintfln("Error navigating.  Aborting")
			return
		}
		fmt.printfln("Steps taken after %c: %d", p, nav.total_steps_taken)
	}

	fmt.printfln("Total distance traveled: %d", nav.total_steps_taken)
}
