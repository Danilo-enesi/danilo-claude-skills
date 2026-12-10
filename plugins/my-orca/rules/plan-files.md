# Rule: where the plan goes and when it may be overwritten

## Files

- `tasks/plan.md` and `tasks/todo.md`, in the project root (the git root of the current folder). Create `tasks/` if it is missing.
- Always these two names. A new plan never creates `plan-2.md`, `plan-old.md`, dated copies or any other artifact.
- Nothing else in `tasks/` is read as part of the plan, changed, renamed or deleted (a project may keep other files there).
- `plan.md` is the document (decisions, tasks, model table, orchestrator instructions); `todo.md` is the checklist of the same tasks and checkpoints.
- Written in the language of the user's request.

## Overwriting

`scripts/prepare.sh` prints the state of the previous plan:

| Output | Meaning | What to do |
|---|---|---|
| `NEW` | no plan yet | write |
| `DONE` | the previous `todo.md` has no unchecked task | overwrite the two files |
| `PENDING` (exit 2) | unchecked tasks left, maybe mid-build in another session | same work being revised or extended → update in place; **different work → stop and ask** (finish the old plan, discard it explicitly, or say where the new one goes) |

Never delete or overwrite an unfinished plan on your own.

## Status line

The second block of `plan.md` is `Status: <value>`, changed only with `scripts/status.sh`:
`awaiting approval` → `approved` → `running` → `done`. Workers are never started while it is `awaiting approval`.
