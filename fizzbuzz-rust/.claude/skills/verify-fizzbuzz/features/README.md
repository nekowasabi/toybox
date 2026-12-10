# fizzbuzz verification map

This directory is the maintained source for verifying the user-facing behavior of the
`fizzbuzz` Rust CLI. Read the index before driving the binary, then use the matching feature
file as the recipe.

## Baseline preconditions

- The repo root is the directory containing `Cargo.toml`.
- Build once with `cargo build --release`; the binary is `target/release/fizzbuzz`.
- Run `sh .claude/skills/verify-fizzbuzz/doctor.sh` and require `doctor: ok`.
- Never drive a binary that did not pass Doctor.
- The CLI is stateless: it writes no files, opens no port, and keeps no data between runs.
  Each drive is an independent process invocation.

## Driving conventions

- Start every recipe from a built binary unless its preconditions say otherwise.
- The harness is the binary itself. One user action = one process invocation.
- Capture stdout, stderr, and the exit code together for every drive.
- Treat every command as literal. Keep numbers and flags unchanged.
- Compare the whole stdout against the expected sequence, not just the last line.
- Evidence goes to `verification/evidence/<run_id>/<feature>/` as `stdout.txt`, `stderr.txt`,
  `exit.txt`, and `args.txt`. Cleanup must not remove it.

## Proof and skip reporting

- Capture the command line and the resulting state, not only the final screen.
- CLI proof includes the command, stdout, stderr, and exit code.
- Boundary proof shows Fizz at 3, Buzz at 5, and FizzBuzz at 15 in one captured run.
- Error proof shows the stderr message and the non-zero exit code, not just failure.
- Record the feature id and the exact arguments used with every artifact.
- Report an unreachable path with the attempted command and the unmet precondition.
- Do not report a skipped entry point as verified through a different path.

## Feature entry contract

Each feature file starts with an H1 title and one paragraph describing the user-visible
behavior. It then uses exactly four H2 sections in this order.

1. `Sub-features` lists short IDs with one line for each behavior.
2. `How to get to it (user POV)` lists every user entry point.
3. `Driving it with the fizzbuzz binary` starts with `Preconditions:` and uses labeled bullets
   that pair each user action with an exact command and observable result.
4. `Gotchas` lists traps that can waste or invalidate a verification run.

Keep implementation details out of the map. Name only user paths, stable handles, required
state, commands, and observable proof.

## Features

- [Default run](./default-run.md) covers `fizzbuzz` with no arguments printing `1..=15`.
- [Custom max](./custom-max.md) covers `fizzbuzz END` printing `1..=END`.
- [Custom range](./custom-range.md) covers `fizzbuzz START END` printing an arbitrary range.
- [Boundaries](./boundaries.md) covers Fizz/Buzz/FizzBuzz correctness at 3, 5, and 15.
- [Errors](./errors.md) covers invalid input, inverted range, and too many arguments.