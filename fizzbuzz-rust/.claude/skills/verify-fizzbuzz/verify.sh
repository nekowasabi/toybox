#!/bin/sh
# Doctor -> Drive one feature -> Evidence -> Cleanup in one invocation.
# Usage: sh verify.sh <feature-id>
# Feature ids: default-run | custom-max | custom-range | boundaries | errors
# Exits 0 only when Doctor passes, the drive matches expected output+exit code,
# and the evidence was written. Prints one "## verify" line on success.
set -u

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
SKILL="$ROOT/.claude/skills/verify-fizzbuzz"
BIN="$ROOT/target/release/fizzbuzz"
FEATURE="${1:-}"

[ -n "$FEATURE" ] || { echo "usage: sh verify.sh <feature-id>" >&2; exit 2; }

RUN_ID="$(date +%Y%m%d-%H%M%S)"
EVID="$ROOT/verification/evidence/$RUN_ID/$FEATURE"
mkdir -p "$EVID"

# --- Doctor ---------------------------------------------------------------
sh "$SKILL/doctor.sh" || exit 1

# --- expected sequence generator -----------------------------------------
# expected_sequence START END -> one line per number, fizzbuzz rules applied.
expected_sequence() {
  n="$1"; end="$2"
  while [ "$n" -le "$end" ]; do
    if [ $((n % 15)) -eq 0 ]; then echo "FizzBuzz"
    elif [ $((n % 3)) -eq 0 ]; then echo "Fizz"
    elif [ $((n % 5)) -eq 0 ]; then echo "Buzz"
    else echo "$n"
    fi
    n=$((n + 1))
  done
}

# run_drive <stdout-file> <stderr-file> -- runs the binary for this feature.
# Sets DRIVE_ARGS for the caller to record.
run_drive() {
  case "$FEATURE" in
    default-run)  DRIVE_ARGS="(none)";            "$BIN" ;;
    custom-max)   DRIVE_ARGS="20";                "$BIN" 20 ;;
    custom-range) DRIVE_ARGS="3 20";              "$BIN" 3 20 ;;
    boundaries)   DRIVE_ARGS="1 15";              "$BIN" 1 15 ;;
    errors)       DRIVE_ARGS="abc";               "$BIN" abc ;;
    *) echo "verify: unknown feature '$FEATURE'" >&2; exit 2 ;;
  esac
}

# --- Drive + capture evidence --------------------------------------------
run_drive >"$EVID/stdout.txt" 2>"$EVID/stderr.txt"
echo $? >"$EVID/exit.txt"
printf '%s\n' "$DRIVE_ARGS" >"$EVID/args.txt"

EXIT_CODE="$(cat "$EVID/exit.txt")"

# --- Check ----------------------------------------------------------------
fail() { printf 'verify: %s\n' "$1" >&2; exit 1; }

case "$FEATURE" in
  default-run|custom-max|custom-range|boundaries)
    [ "$EXIT_CODE" -eq 0 ] || fail "expected exit 0, got $EXIT_CODE"
    case "$FEATURE" in
      default-run)  expected_sequence 1 15 >"$EVID/expected.txt" ;;
      custom-max)   expected_sequence 1 20 >"$EVID/expected.txt" ;;
      custom-range) expected_sequence 3 20 >"$EVID/expected.txt" ;;
      boundaries)   expected_sequence 1 15 >"$EVID/expected.txt" ;;
    esac
    diff -u "$EVID/expected.txt" "$EVID/stdout.txt" >"$EVID/diff.txt" 2>&1 \
      || fail "stdout did not match expected sequence (see $EVID/diff.txt)"
    # boundaries additionally pins the three labels at their canonical numbers.
    if [ "$FEATURE" = "boundaries" ]; then
      sed -n '3p' "$EVID/stdout.txt" | grep -qx "Fizz"     || fail "line 3 is not Fizz"
      sed -n '5p' "$EVID/stdout.txt" | grep -qx "Buzz"     || fail "line 5 is not Buzz"
      sed -n '15p' "$EVID/stdout.txt" | grep -qx "FizzBuzz" || fail "line 15 is not FizzBuzz"
    fi
    ;;
  errors)
    [ "$EXIT_CODE" -eq 2 ] || fail "expected exit 2, got $EXIT_CODE"
    grep -q "not a non-negative integer" "$EVID/stderr.txt" \
      || fail "stderr missing the expected message"
    ;;
esac

# --- Cleanup (CLI writes no scratch; just confirm evidence survived) ------
[ -d "$EVID" ] || fail "evidence directory vanished: $EVID"

printf '## verify %s: pass (feature=%s run_id=%s evidence=%s)\n' \
  "$FEATURE" "$FEATURE" "$RUN_ID" "$EVID"