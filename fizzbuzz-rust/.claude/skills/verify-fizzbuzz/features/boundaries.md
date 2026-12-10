# Boundaries

The FizzBuzz labels must flip at the right numbers: `Fizz` on multiples of 3, `Buzz` on
multiples of 5, and `FizzBuzz` on multiples of both. The canonical proof is the run
`1..=15`, which contains each label at its smallest occurrence.

## Sub-features

- `boundary-fizz` prints `Fizz` at 3, 6, 9, 12.
- `boundary-buzz` prints `Buzz` at 5, 10.
- `boundary-fizzbuzz` prints `FizzBuzz` at 15.
- `boundary-plain` prints the bare number elsewhere (1, 2, 4, 7, 8, 11, 13, 14).

## How to get to it (user POV)

- Type `fizzbuzz 1 15` in a terminal to print the full canonical range.

## Driving it with the fizzbuzz binary

Preconditions:

- `target/release/fizzbuzz` exists and passed `doctor.sh`.

- **Canonical range.** Run `./target/release/fizzbuzz 1 15`. Exit code `0`, stderr empty.
- **Pin the labels.** Line 3 is `Fizz`, line 5 is `Buzz`, line 15 is `FizzBuzz`. Lines 1, 2,
  4, 7, 8, 11, 13, 14 are the bare numbers.
- **Proof.** Capture the run with `sh .claude/skills/verify-fizzbuzz/verify.sh boundaries`.
  The helper diffs the whole stdout against the expected sequence and separately asserts
  lines 3, 5, and 15. Evidence lands in `verification/evidence/<run_id>/boundaries/`.

## Gotchas

- 15 is the only FizzBuzz in `1..=15`. A run that ends at 14 never shows it.
- The order of the divisibility checks matters: 15 must be `FizzBuzz`, not `Fizz` or `Buzz`.
  A wrong match order silently mislabels multiples of 15.
- Do not prove boundaries from a range that starts above 1; the smallest occurrences of each
  label are what make the proof meaningful.