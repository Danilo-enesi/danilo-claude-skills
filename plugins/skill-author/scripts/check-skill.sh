#!/usr/bin/env bash
# Usage: check-skill.sh <path/to/SKILL.md>. Structural check only; atomicity and clarity are manual (rules/checklist.md).
f="$1"; [ -f "$f" ] || { echo "FAIL no such file: $f"; exit 2; }
fail=0
bad() { echo "FAIL $1"; fail=1; }
dir=$(basename "$(dirname "$f")")
name=$(sed -n 's/^name: *//p' "$f" | head -1)
desc=$(sed -n 's/^description: *//p' "$f" | head -1)
[ -n "$name" ] || bad "frontmatter: name missing"
[ -n "$desc" ] || bad "frontmatter: description missing"
[ -z "$name" ] || [ "$name" = "$dir" ] || bad "name '$name' != folder '$dir'"
echo "$name" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$' || bad "name not kebab-case"
[ "${#desc}" -le 600 ] || bad "description over 600 chars (${#desc})"
grep -q '^\*\*Golden rule' "$f" || bad "golden rule line missing"
grep -qi '^## *steps' "$f" || bad "## Steps missing"
grep -qi '^## *rules' "$f" || bad "## Rules missing"
grep -qi '^## *output' "$f" || bad "## Output format missing"
grep -qi 'do not use\|not for' "$f" || bad "limits (do not use / not for) missing"
grep -qE '^ *Do:|^Do:' "$f" && grep -qE "^ *Don't:" "$f" || bad "Do:/Don't: lists missing"
lines=$(wc -l < "$f"); [ "$lines" -le 80 ] || bad "body $lines lines (>80): move detail to rules/ or templates/"
root="$(cd "$(dirname "$f")/../.." && pwd)"
for r in $(grep -oE '(rules|templates|data|scripts)/[A-Za-z0-9._-]+' "$f" | sort -u); do
  [ -e "$root/$r" ] || bad "cited file missing: $r"
done
[ "$fail" = 0 ] && echo "PASS $f"
exit $fail
