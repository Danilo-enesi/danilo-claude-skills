#!/usr/bin/env bash
# Validates tasks/plan.md and tasks/todo.md written by /my-orca:plan: sections, status, tasks with all their fields,
# a model and an effort for every task, a checklist that matches, the orchestrator instructions.
# Usage: check-plan.sh [project-root]
source "$(dirname "$0")/lib.sh" "$@"

need_file plan-files "$PLAN" || { done_checks check-plan; exit $?; }
need_file plan-files "$TODO" || { done_checks check-plan; exit $?; }

# Status line
status="$(grep -m1 '^Status:' "$PLAN" | sed 's/^Status: *//')"
case "$status" in
  "awaiting approval"|approved|running|done) ok plan-files "Status: $status" ;;
  *) fail plan-files "plan.md needs a line 'Status: awaiting approval|approved|running|done' (found: '${status:-none}')" ;;
esac

# Required sections
for section in "Overview" "Architecture Decisions" "Tasks" "Model and effort per task" "Orchestrator instructions"; do
  grep -q "^## ${section}\$" "$PLAN" && ok plan-files "section ${section}" || fail plan-files "plan.md has no '## ${section}' section"
done

# Tasks: "<n> <has acceptance> <has verification> <has dependencies> <has files> <scope>"
tasks=()
while read -r n ac ver dep fil scope; do
  [ -n "$n" ] || continue
  tasks+=("$n")
  missing=()
  [ "$ac" = 1 ] || missing+=("Acceptance criteria")
  [ "$ver" = 1 ] || missing+=("Verification")
  [ "$dep" = 1 ] || missing+=("Dependencies")
  [ "$fil" = 1 ] || missing+=("Files")
  case "$scope" in
    XS|S|M|L) ;;
    XL) fail task-cutting "Task $n is XL: split it" ;;
    *) missing+=("Estimated scope (XS|S|M|L)") ;;
  esac
  if [ ${#missing[@]} -eq 0 ]; then ok task-cutting "Task $n complete"; else fail task-cutting "Task $n is missing: ${missing[*]}"; fi
done < <(awk '
  function emit() { if (n != "") print n, ac, ver, dep, fil, (scope == "" ? "-" : scope) }
  /^### Task [0-9]+:/ { emit(); n = $3; sub(":", "", n); ac = ver = dep = fil = 0; scope = ""; next }
  /^##+ / { emit(); n = ""; next }
  /\*\*Acceptance criteria/ { ac = 1 }
  /\*\*Verification/ { ver = 1 }
  /\*\*Dependencies/ { dep = 1 }
  /\*\*Files/ { fil = 1 }
  /\*\*Estimated scope:\*\*/ { s = $0; sub(/.*\*\*Estimated scope:\*\*[ \t]*/, "", s); split(s, w, /[ \t]/); scope = w[1] }
  END { emit() }
' "$PLAN")

[ ${#tasks[@]} -gt 0 ] || fail task-cutting "no '### Task N: title' found under '## Tasks'"
grep -q '^### Checkpoint' "$PLAN" || fail task-cutting "no '### Checkpoint' in plan.md (one every 2-3 tasks)"

# Model and effort table: one row per task, valid values, Haiku never above medium
table="$(awk '/^## Model and effort per task/ {f=1; next} /^## / {f=0} f && /^\|[ \t]*[0-9]+[ \t]*\|/ { for (i = 2; i <= 4; i++) gsub(/[ \t]/, "", $i); print $2, tolower($3), tolower($4) }' FS='|' "$PLAN")"
for n in "${tasks[@]}"; do
  row="$(printf '%s\n' "$table" | awk -v n="$n" '$1 == n {print; exit}')"
  if [ -z "$row" ]; then fail models-effort "Task $n has no row in 'Model and effort per task'"; continue; fi
  read -r _ model effort <<<"$row"
  case "$model" in opus|sonnet|haiku) ;; *) fail models-effort "Task $n: model '$model' is not opus, sonnet or haiku"; continue ;; esac
  case "$effort" in low|medium|high|xhigh|max) ;; *) fail models-effort "Task $n: effort '$effort' is not low, medium, high, xhigh or max"; continue ;; esac
  if [ "$model" = haiku ] && [ "$effort" != low ] && [ "$effort" != medium ]; then
    fail models-effort "Task $n: haiku never goes above medium (found $effort)"
  else
    ok models-effort "Task $n: $model / $effort"
  fi
done

# Orchestrator instructions: the four subsections, with some content
for sub in "Order and parallel groups" "Shared contract" "Worker rules" "Review and report"; do
  grep -q "^### ${sub}\$" "$PLAN" && ok orchestrator-instructions "subsection ${sub}" || fail orchestrator-instructions "plan.md has no '### ${sub}' under 'Orchestrator instructions'"
done

# todo.md: every task as a checkbox, at least one checkpoint
for n in "${tasks[@]}"; do
  grep -Eq "^- \[[ x]\] Task ${n}( |:)" "$TODO" || fail plan-files "todo.md has no '- [ ] Task ${n} (...)' line"
done
grep -qi 'checkpoint' "$TODO" || fail plan-files "todo.md has no checkpoint"
[ "$(grep -Ec '^- \[[ x]\] Task [0-9]+' "$TODO")" -eq "${#tasks[@]}" ] && ok plan-files "todo.md matches plan.md (${#tasks[@]} tasks)" || fail plan-files "todo.md and plan.md have a different number of tasks"

printf -- 'Tasks: %d -> writer: %s\n' "${#tasks[@]}" "$([ "${#tasks[@]}" -le 5 ] && echo haiku || echo 'sonnet (effort low)')"
done_checks check-plan
