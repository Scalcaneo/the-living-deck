#!/usr/bin/env bash
# Run from the project root. Add --art for render-based inspection and sheet regeneration.
set -euo pipefail
engine=${GODOT:-.tools/godot}
if ! test -x "$engine"; then
    engine=${GODOT:-godot}
fi
mkdir -p .work
export GODOT_SILENCE_ROOT_WARNING=1
"$engine" --headless --import > .work/import.log 2>&1
if grep -E 'ERROR:|SCRIPT ERROR:' .work/import.log; then exit 1; fi
fixture() {
    name="$1"
    shift
    timeout 90 "$engine" "$@" --script "tests/$name.gd" -- --test 2>&1 | tee ".work/$name.log"
    if grep -q 'ERROR:' ".work/$name.log"; then exit 1; fi
}
for test_case in rules rules_replay barrage rookery cycle archive inputs session lesson motion cast walkthrough; do
    fixture "$test_case" --headless --fixed-fps 60
done
fixture sound --headless
fixture music --headless
for rate in 30 60 120; do
    timeout 30 "$engine" --headless --fixed-fps "$rate" --script tests/clocks.gd -- --test "$rate" 2>&1 | tee ".work/clock-$rate.log"
    if grep -q 'ERROR:' ".work/clock-$rate.log"; then exit 1; fi
done
if [[ ${1:-} == --art ]]; then
    for test_case in fauna miniatures vesper_art bestiary cast_plates cast_reference; do
        fixture "$test_case" --audio-driver Dummy
    done
fi
