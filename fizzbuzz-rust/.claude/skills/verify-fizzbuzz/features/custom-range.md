# Custom range

`fizzbuzz START END` prints the FizzBuzz sequence for the inclusive range `START..=END`,
letting a user inspect any window of numbers rather than always starting at 1.

## Sub-features

- `range-two-arg` runs `fizzbuzz START END` and prints `START..=END` inclusive.
- `range-exit` exits with code 0 and writes nothing to stderr.

## How to get to it (user POV)

- Type `fizzbuzz 3 20` in a terminal to print `3..=20`.

## Driving it with the fizzbuzz binary

Preconditions:

- `target/release/fizzbuzz` exists and passed `doctor.sh`.

- **Two-argument run.** Run `./target/release/fizzbuzz 3 20`. Exit code `0`, stderr empty,
  and stdout is the 18 lines for `3..=20`, beginning with `Fizz` at line 3 and ending with
  `Buzz` at line 20.
- **Proof.** Capture the run with `sh .claude/skills/verify-fizzbuzz/verify.sh custom-range`.
  Evidence lands in `verification/evidence/<run_id>/custom-range/`.

## Gotchas

- The range is inclusive of both ends. `3 20` produces 18 lines, not 17.
- Argument order is start then end. `20 3` is an inverted range and is an error, handled in
  `errors.md`, not here.
- A range that skips 1 still applies the divisibility rules; the labels do not depend on the
  start value.