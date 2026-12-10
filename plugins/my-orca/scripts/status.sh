#!/usr/bin/env bash
# Sets the "Status:" line of tasks/plan.md: awaiting approval | approved | running | done.
# Usage: status.sh "<status>" [project-root]
value="$1"
ROOT="${2:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
PLAN="$ROOT/tasks/plan.md"

case "$value" in
  "awaiting approval"|approved|running|done) ;;
  *) echo "Usage: status.sh \"awaiting approval|approved|running|done\" [project-root]" >&2; exit 3 ;;
esac
[ -f "$PLAN" ] || { echo "missing tasks/plan.md" >&2; exit 1; }
grep -q '^Status:' "$PLAN" || { echo "tasks/plan.md has no Status: line" >&2; exit 1; }

sed -i "s/^Status:.*/Status: ${value}/" "$PLAN"
echo "Status: ${value}"
