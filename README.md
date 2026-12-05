# AoCGD (Advent of Code Godot)

This is a library/tool for completing [Advent of Code](https://adventofcode.com) in godot.

## Setup
- Clone, fork, or just download the files as you wish.
- Import the project into godot (at least 4.7.stable)
- After opening, you should get some parse errors (this is intentional)
- Create a new script that holds a `Days` class that extends `DaysClass`
- Name your day solutions `day_[num]`, and the part solutions `day_[num]_part_[other_num]`
- The day solutions should `main.log_message` the part 1 solution, and return the part 2 solution.
- All day and day part solutions should have one string parameter with a default value. This is the input.

## Usage
- Firstly, get your session identification code from advent of code (inspect the page, go to cookies, and copy the value under "session")
- Enter that by doing `id [code here]` in the console.
- Day ids are just the number if you want the day, or the number : the part if you want a specific part (ex, 4:1 for day 4 part 1, or just 4 for day 4)
- Run a day with your puzzle input by doing `[day id]`
- Run a day with its *default* value by doing `_[day id]`
- Run a day with a string input by doing `[day id] [input]`
- Use `year [year]` to set the year. Defaults to 2026.
