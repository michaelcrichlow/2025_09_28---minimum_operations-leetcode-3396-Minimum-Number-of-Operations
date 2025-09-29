package test

import "core:fmt"
import "core:mem"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:math"
import "core:sys/windows"
import "core:time"
import "core:unicode"
import p_str "python_string_functions"
import p_list "python_list_functions"
import p_int "python_int_functions"
import p_float "python_float_functions"
import p_heap "python_heap_functions"
print :: fmt.println
printf :: fmt.printf

DEBUG_MODE :: false

main :: proc() {

    when DEBUG_MODE {
        // tracking allocator
        track: mem.Tracking_Allocator
        mem.tracking_allocator_init(&track, context.allocator)
        context.allocator = mem.tracking_allocator(&track)

        defer {
            if len(track.allocation_map) > 0 {
                fmt.eprintf(
                    "=== %v allocations not freed: context.allocator ===\n",
                    len(track.allocation_map),
                )
                for _, entry in track.allocation_map {
                    fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
                }
            }
            if len(track.bad_free_array) > 0 {
                fmt.eprintf(
                    "=== %v incorrect frees: context.allocator ===\n",
                    len(track.bad_free_array),
                )
                for entry in track.bad_free_array {
                    fmt.eprintf("- %p @ %v\n", entry.memory, entry.location)
                }
            }
            mem.tracking_allocator_destroy(&track)
        }

        // tracking temp_allocator
        track_temp: mem.Tracking_Allocator
        mem.tracking_allocator_init(&track_temp, context.temp_allocator)
        context.temp_allocator = mem.tracking_allocator(&track_temp)

        defer {
            if len(track_temp.allocation_map) > 0 {
                fmt.eprintf(
                    "=== %v allocations not freed: context.temp_allocator ===\n",
                    len(track_temp.allocation_map),
                )
                for _, entry in track_temp.allocation_map {
                    fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
                }
            }
            if len(track_temp.bad_free_array) > 0 {
                fmt.eprintf(
                    "=== %v incorrect frees: context.temp_allocator ===\n",
                    len(track_temp.bad_free_array),
                )
                for entry in track_temp.bad_free_array {
                    fmt.eprintf("- %p @ %v\n", entry.memory, entry.location)
                }
            }
            mem.tracking_allocator_destroy(&track_temp)
        }
    }

    // main work
    print("Hello from Odin!")
    windows.SetConsoleOutputCP(windows.CODEPAGE.UTF8)
    start: time.Time = time.now()

    // code goes here
    // print(pivot_integer_01(8))
    buffer := [101]u8{}

    // print(int_pow(2,3))
    print(minimum_operations_02({1,2,3,4,2,3,3,5,7}, buffer[:]))  // 2
    // buffer = {}
    print(minimum_operations_02({4,5,6,4,4}, buffer[:]))          // 2
    // buffer = {}
    print(minimum_operations_02({6,7,8,9}, buffer[:]))            // 0S
    // buffer = {}


    elapsed: time.Duration = time.since(start)
    print("Odin took:", elapsed)

    free_all(context.temp_allocator)
}

pivot_integer :: proc(n: int) -> int {
    if n == 1 { return 1 }
    
    local_array := make([]int, n)
    defer delete(local_array)

    num := 1
    for i in 0 ..< n {
        local_array[i] = num
        num += 1
    }

    for i in 1 ..< n+1 {
        if sum_iterable(local_array[:i + 1]) == sum_iterable(local_array[i:]) {
            // print("found one!", i + 1)
            return i + 1
        }
    }
    
    return -1
}

pivot_integer_01 :: proc(n: int) -> int {
    y := (n * n + n) / 2
    x := int(sqrt(y))
    return x if x * x == y else -1
}


// simple, 'first way I thought of' solution
// Average Time in Debug Build:       5643 ns
// Average Time in Optimized Build:   1372 ns
minimum_operations :: proc(nums: []int) -> int {
    _nums := nums
    count := 0
    i := 0

    for (len(_nums) != len(set(_nums, context.temp_allocator))) && len(_nums) > 0 {
        if i >= len(nums) { break }

        i += 3
        count += 1
        if i < len(nums) - 1 {
            _nums = nums[i:]
        } else {
            break
        }
    }

    return count
}


// another solution
// Average Time in Debug Build:      3901 ns
// Average Time in Optimized Build:   729 ns
minimum_operations_01 :: proc(nums: []int) -> int {
    local_map := make(map[int]int)
    defer delete(local_map)

    count := 0

    #reverse for val, i in nums {
        if val not_in local_map { 
            local_map[val] += 1 
        } else {
            count = (i / 3) + 1
            break
        }
    }

    return count
}


// better, more efficient solution
// Average Time in Debug Build:       106 ns
// Average Time in Optimized Build:    23 ns
minimum_operations_02 :: proc(nums: []int, buf: []u8) -> int {
    count := 0

    #reverse for val, i in nums {
        if buf[val] != 0 {
            count = (i / 3) + 1
            break
        } else {
            buf[val] += 1
        }
    }

    // clear buffer
    // for i in 0 ..< len(buf) {
    //     buf[i] = 0
    // }
    // buf = {}
    clear_slice(buf)

    // rune_slice()

    return count
}


/*
PYTHON:
def minimum_operations(nums):
    _nums = nums[:]
    count = 0
    i = 0

    while len(_nums) != len(set(_nums)) and len(_nums) > 0:
        if i >= len(nums):
            break
        i += 3
        count += 1
        if i < len(nums) - 1:
            _nums = nums[i:]
        else:
            break

        print(_nums)

    return count
*/


