---
name: verify-fizzbuzz
description: Verifies the fizzbuzz Rust CLI (the `fizzbuzz` binary that prints the FizzBuzz sequence for a number range). Use it whenever src/lib.rs, src/main.rs, the argument grammar, or the default range changes and you need proof the real binary still behaves for a user. Surface is the command line. Reach for it before claiming a fizzbuzz change works.
---

# verify-fizzbuzz

Proof that the `fizzbuzz` Rust CLI behaves for a real user. The app is a short-lived
command-line program: there is no server, no port, and no data directory. "Launch" means
build the binary once; every drive is a separate process invocation of that binary.

The repo root is the directory containing `Cargo.toml`. All paths below are relative to it.

## Launch

Build the release binary:

```sh
cargo build --release
```

The binary lands at `target/release/fizzbuzz`. Ready means the binary exists and answers:

```sh
./target/release/fizzbuzz --help   # exit code 0, prints usage
```

A successful compile alone is not ready: the binary must exist and run. `cargo build` is
idempotent — running it again on an unchanged tree is a no-op that still leaves a runnable
binary, so launching from a clean tree and from an already-built tree both reach the same
ready state.

There is no server to keep alive and no teardown beyond removing scratch state. Do not kill
anything by process name; the binary exits on its own after each run.

## Doctor

Run this first whenever anything looks off. It is read-only and answers "is this instance
worth driving?".

```sh
sh .claude/skills/verify-fizzbuzz/doctor.sh
```

It checks, in order, and fails fast with the exact missing piece:

1. `cargo` and `rustc` are on `PATH` (host prerequisite; the agent has no terminal, so a
   sudo-style prompt cannot be answered — check up front instead of mid-launch).
2. `target/release/fizzbuzz` exists and is executable.
3. `./target/release/fizzbuzz --help` exits 0.
4. `./target/release/fizzbuzz --version` prints `fizzbuzz <semver>` matching `Cargo.toml`.

If step 1 fails, the toolchain is missing — install Rust before driving. If step 2 fails,
run `cargo build --release`. Never drive a binary that did not pass Doctor.

## Drive

The harness is the binary itself. Each user action is one process invocation; capture
stdout, stderr, and the exit code together. Stable handles are the argument grammar and the
exact output strings — not positions or timing.

Grammar (from `src/main.rs`):

- `fizzbuzz` → prints `1..=15`
- `fizzbuzz END` → prints `1..=END`
- `fizzbuzz START END` → prints `START..=END`
- `fizzbuzz -h|--help` → usage, exit 0
- `fizzbuzz -V|--version` → version, exit 0
- non-integer arg, `START > END`, or more than 2 numbers → stderr message + exit 2

Drive a feature by running the exact command from its feature file and comparing the captured
stdout against the expected sequence. See `features/` for the maintained map.

## Evidence

For every drive, capture all three of:

- stdout (the printed sequence),
- stderr (empty on success, the message on error),
- exit code (`0` on success, `2` on usage error).

Write them to `verification/evidence/<run_id>/<feature>/` where `<run_id>` is a timestamp
(`date +%Y%m%d-%H%M%S`) and `<feature>` is the feature id from the map. Save each as
`stdout.txt`, `stderr.txt`, and `exit.txt`.

Proof standards:

- Exercise the real user path — run the binary the way a user would, not a test-only hook.
- Capture the action and the resulting state: the command line and the full output, not just
  the last line.
- Verify side effects alongside visible output: for a pure printer the side effect is the
  exact byte stream and exit code, so diff the whole stdout against the expected sequence.
- Boundary proof must show Fizz at 3, Buzz at 5, and FizzBuzz at 15 in one captured run.
- Error proof must show the stderr message and the non-zero exit code, not just that it failed.

## Cleanup

The binary is short-lived, so there are no processes to stop and no ports to free. Cleanup
removes scratch state only:

- Delete any temporary files a drive created (there are none by default; the CLI writes
  nothing to disk).
- Do NOT remove `verification/evidence/` — proof artifacts survive teardown.
- Do NOT remove `target/` unless you intend to force a rebuild; it is the build cache, not
  scratch.

After cleanup, confirm the evidence directory still exists at the named location.

## Helpers

- `.claude/skills/verify-fizzbuzz/doctor.sh` — the read-only preflight above. Executable.
- `.claude/skills/verify-fizzbuzz/verify.sh` — runs Doctor, drives one mapped feature,
  captures evidence, and cleans up in one invocation. Executable. Usage:

```sh
sh .claude/skills/verify-fizzbuzz/verify.sh <feature-id>
```

Feature ids: `default-run`, `custom-max`, `custom-range`, `boundaries`, `errors`. It exits 0
only when Doctor passes, the drive matches the expected output and exit code, and the evidence
was written. It prints a single `## verify` line on success.