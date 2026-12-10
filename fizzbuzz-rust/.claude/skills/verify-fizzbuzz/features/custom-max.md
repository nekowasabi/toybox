# Custom max

`fizzbuzz END` prints the FizzBuzz sequence for `1..=END`, letting a user choose how far the
sequence runs while keeping the start fixed at 1.

## Sub-features

- `max-single-arg` runs `fizzbuzz END` and prints `1..=END`.
- `max-exit` exits with code 0 and writes nothing to stderr.

## How to get to it (user POV)

- Type `fizzbuzz 20` in a terminal to print `1..=20`.

## Driving it with the fizzbuzz binary

Preconditions:

- `target/release/fizzbuzz` exists and passed `doctor.sh`.

- **Single-argument run.** Run `./target/release/fizzbuzz 20`. Exit code `0`, stderr empty,
  and stdout is the 20 lines for `1..=20`, ending in `Buzz` at line 20.
- **Proof.** Capture the run with `sh .claude/skills/verify-fizzbuzz/verify.sh custom-max`.
  Evidence lands in `verification/evidence/<run_id>/custom-max/`.

## Gotchas

- The single argument is the end, not the start. `fizzbuzz 20` prints 20 lines, not lines
  starting at 20.
- Line 20 is `Buzz` (20 is divisible by 5 but not 3). Do not expect `FizzBuzz` there.
- A non-integer argument is an error, handled in `errors.md`, not here.