#!/usr/bin/env bash
# Exit 0 = pass, 1 = fail. Passes when no task is defined.
cd "$(dirname "$0")/.." || exit 1
[ -f SPEC.md ] || { echo "FAIL: SPEC.md is missing"; exit 1; }
grep -qx 'TASK: (none)' SPEC.md && exit 0
f=output/draft.md
[ -s "$f" ] || { echo "FAIL: $f is missing or empty"; exit 1; }
grep -q '^## Sources' "$f" || { echo "FAIL: no '## Sources' section"; exit 1; }
sed -n '/^## Sources/,$p' "$f" | grep -qE 'https?://' || { echo "FAIL: no link under Sources"; exit 1; }
echo PASS
