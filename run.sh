#!/usr/bin/env bash
# Checks the proofs, checks that the wrong claims are refused, then runs the Rust version.
set -uo pipefail
cd "$(dirname "$0")"
antt="$PWD/rattle/antt/target/release/antt"
[ -x "$antt" ] || { echo "Build AnTT first, see README.md"; exit 2; }
status=0

echo "== proofs/ : these should be accepted"
(cd proofs && "$antt" check --no-cache src 2>&1 | grep '^src/'; exit "${PIPESTATUS[0]}") \
  && echo "   accepted" || { echo "   REFUSED (not expected)"; status=1; }

for claim in parked overflow; do
  echo; echo "== proofs-rejected/$claim : this should be refused"
  (cd "proofs-rejected/$claim" && "$antt" check --no-cache src 2>&1 | grep 'TacticRefused'; exit "${PIPESTATUS[0]}")
  # AnTT exits with 1 when it refuses a file; anything else means something is broken.
  if [ $? -eq 1 ]; then echo "   refused, as expected"; else echo "   NOT refused normally"; status=1; fi
done

echo; echo "== rust-overflow : tests, then the release build"
(cd rust-overflow && cargo test --release 2>&1 | grep '^test ' && cargo run --release --quiet) || status=1
exit $status
