#!/usr/bin/env bash
# Runs every tests/inputs/*.qc through build/quectoc-parser and compares stdout,
# stderr and exit status with tests/expected/<name>.{out,err,status}.
# Observed results are written to tests/observed/.  Exit status 1 if any FAIL.
cd "$(dirname "$0")/.." || exit 2
BIN=build/quectoc-parser
[ -x "$BIN" ] || { echo "build first: make"; exit 2; }
mkdir -p tests/observed
pass=0; fail=0
for f in tests/inputs/*.qc; do
    n=$(basename "$f" .qc)
    "$BIN" < "$f" > "tests/observed/$n.out" 2> "tests/observed/$n.err"
    echo $? > "tests/observed/$n.status"
    if cmp -s "tests/observed/$n.out"    "tests/expected/$n.out"  &&
       cmp -s "tests/observed/$n.err"    "tests/expected/$n.err"  &&
       cmp -s "tests/observed/$n.status" "tests/expected/$n.status"; then
        echo "PASS  $n"; pass=$((pass+1))
    else
        echo "FAIL  $n"; fail=$((fail+1))
    fi
done
echo "---- $pass passed, $fail failed"
[ "$fail" -eq 0 ]
