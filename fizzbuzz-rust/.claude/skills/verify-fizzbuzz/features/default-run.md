# Default run

`fizzbuzz` with no arguments prints the FizzBuzz sequence for `1..=15`, the smallest range
that shows Fizz, Buzz, and FizzBuzz in one run. This is the zero-argument entry point a user
gets by typing the bare command.

## Sub-features

- `default-zero-arg` runs the binary with no arguments and prints `1..=15`.
- `default-exit` exits with code 0 and writes nothing to stderr.

## How to get to it (user POV)

- Type `fizzbuzz` in a terminal with no arguments.

## Driving it with the fizzbuzz binary

Preconditions:

- `target/release/fizzbuzz` exists and passed `doctor.sh`.

- **Zero-argument run.** Run `./target/release/fizzbuzz`. Exit code `0`, stderr empty, and
  stdout is exactly the 15 lines `1 2 Fizz 4 Buzz Fizz 7 8 Fizz Buzz 11 Fizz 13 14 FizzBuzz`,
  one per line.
- **Proof.** Capture the run with `sh .claude/skills/verify-fizzbuzz/verify.sh default-run`.
  Evidence lands in `verification/evidence/<run_id>/default-run/` as `stdout.txt`,
  `stderr.txt`, `exit.txt`, and `args.txt`.

## Gotchas

- The default upper bound is 15, not 100. Do not assert a 100-line output for the bare command.
- Line 15 must be `FizzBuzz`; an off-by-one that stops at 14 hides the FizzBuzz case.
- stderr must be empty on success. A stray warning is a failure, not noise.