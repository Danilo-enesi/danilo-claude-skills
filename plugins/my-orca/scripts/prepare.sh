#!/usr/bin/env bash
# Creates tasks/ and says what is there from a previous plan. Exit 0: safe to write (NEW or DONE). Exit 2: PENDING.
# Usage: prepare.sh [project-root]
source "$(dirname "$0")/lib.sh" "$@"
mkdir -p "$TASKS"

if [ ! -f "$PLAN" ] && [ ! -f "$TODO" ]; then
  echo "NEW: no previous plan in ${TASKS#"$ROOT"/}/"
  exit 0
fi

title="$(head -1 "$PLAN" 2>/dev/null | sed 's/^# *//')"
status="$(grep -m1 '^Status:' "$PLAN" 2>/dev/null | sed 's/^Status: *//')"
open="$(grep -c '^- \[ \]' "$TODO" 2>/dev/null || true)"
others="$(find "$TASKS" -maxdepth 1 -type f ! -name plan.md ! -name todo.md | wc -l | tr -d ' ')"

if [ "${open:-0}" -gt 0 ]; then
  echo "PENDING: ${open} unchecked in tasks/todo.md (\"${title}\", status: ${status:-none})"
  echo "Same work (revise/extend) -> update in place. Different work -> stop and ask, never overwrite (rules/plan-files.md)."
  echo "Other files in tasks/ (never touched): ${others}"
  exit 2
fi

echo "DONE: the previous plan (\"${title}\") has no unchecked tasks: its two files can be overwritten."
echo "Other files in tasks/ (never touched): ${others}"
exit 0
