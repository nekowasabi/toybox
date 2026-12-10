# Errors

Invalid input must fail loudly: a message on stderr and a non-zero exit code, never a silent
empty run or a panic. Three cases are covered: a non-integer argument, an inverted range
(`START > END`), and more than two positional numbers.

## Sub-features

- `error-non-integer` rejects an argument that is not a non-negative integer.
- `error-inverted` rejects `START > END`.
- `error-too-many` rejects more than two positional numbers.
- `error-exit` uses exit code 2 and prints a `usage:` line after the message.

## How to get to it (user POV)

- Type `fizzbuzz abc` to pass a non-integer.
- Type `fizzbuzz 10 3` to invert the range.
- Type `fizzbuzz 1 2 3` to pass three numbers.

## Driving it with the fizzbuzz binary

Preconditions:

- `target/release/fizzbuzz` exists and passed `doctor.sh`.

- **Non-integer.** Run `./target/release/fizzbuzz abc`. Exit code `2`, stdout empty, and
  stderr contains `fizzbuzz: 'abc' is not a non-negative integer` followed by a `usage:` line.
- **Inverted range.** Run `./target/release/fizzbuzz 10 3`. Exit code `2`, stdout empty, and
  stderr contains `fizzbuzz: start 10 is greater than end 3`.
- **Too many arguments.** Run `./target/release/fizzbuzz 1 2 3`. Exit code `2`, stdout empty,
  and stderr contains `fizzbuzz: expected at most 2 numbers, got 3`.
- **Proof.** Capture the non-integer case with `sh .claude/skills/verify-fizzbuzz/verify.sh
  errors`. The helper asserts exit code 2 and the stderr message. Evidence lands in
  `verification/evidence/<run_id>/errors/`.

## Gotchas

- Errors go to stderr, not stdout. Asserting on stdout alone would miss them and see an empty
  success-looking run.
- The exit code is 2, not 1. A check that only tests "non-zero" is weaker than the map claims.
- A panic (exit code 101) is a failure, not a handled error. The message must be the friendly
  `fizzbuzz:` line, not a Rust backtrace.
- `--help` and `--version` exit 0 even though they take no numbers; they are not errors.