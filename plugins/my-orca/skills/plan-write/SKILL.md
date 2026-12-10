---
name: plan-write
description: Write step of /my-orca:plan. A cheap subagent (Haiku up to 5 tasks, Sonnet low from 6) transcribes the designed plan into tasks/plan.md and tasks/todo.md from the templates, then scripts validate it and the work stops for approval. Use when the plan is designed and must be written, or when tasks/plan.md or tasks/todo.md must be rewritten: "write the plan", "save the plan to tasks".
---

# Write the plan

**Golden rule:** the writer copies, it does not think. The plan is already decided; the writer's job is the files.

Paths are relative to the plugin root (`../../` from this skill).

## Steps

1. Pick the writer by the `TASKS: <n>` line of the design (`rules/writer.md`): up to 5 → `model: "haiku"`; 6 or more → `model: "sonnet"`, `effort: "low"`.
2. Fill `templates/writer-brief.md` with the full plan text and the plugin path, and start `Agent(subagent_type: "general-purpose", ...)` with that model. The brief says: copy the text verbatim, do not summarise or reword, write only `tasks/plan.md` and `tasks/todo.md`.
3. Where the files go and when they may be overwritten: `rules/plan-files.md` (only these two files; `scripts/prepare.sh` already told which case applies).
4. Validate: `bash scripts/check-plan.sh`. A `FAIL` goes back to the writer with the line the script printed; if the text itself is wrong, back to the designer.
5. `bash scripts/status.sh "awaiting approval"`.
6. Show the summary and **stop** (`rules/approval.md`).

## Limits

- Never write anything else in `tasks/`, never delete files there.
- Do not start any worker or implement anything from this skill.
