#!/usr/bin/env bash
# Compiles /work/app/main.rt to /work/car. Only for programs that need nothing but Rattle's core library.
# It checks no contracts: this small compiler does not have the prover.
set -euo pipefail

rattle=${RATTLE:-/rattle}/rattle
folder=${FOLDER:-/work}
export ANTT=${ANTT:-${RATTLE:-/rattle}/antt/target/release/antt}

# About 1.5 GB for each job, and at least one job.
memory=$(awk '/^MemAvailable/ { print int($2 / 1500000) }' /proc/meminfo)
jobs=$(nproc)
[ "$memory" -ge "$jobs" ] || jobs=$memory
[ "$jobs" -ge 1 ] || jobs=1
export JOBS=${JOBS:-$jobs} JOB_MEMORY=4 WORK
WORK=$(mktemp -d)

printf 'core %s\napp %s\n' "$rattle/library/core/src/lib.rt" "$folder/app/main.rt" > "$WORK/crates.txt"

echo "Compiling app/main.rt with $JOBS jobs. Lines that begin with 'skipped' are normal."
start=$SECONDS
bash "$rattle/reference/stage0/stage0.sh" --unproved "$WORK/crates.txt" "$folder/car"
echo "Done in $(((SECONDS - start) / 60)) minutes. The program is the file 'car'."
