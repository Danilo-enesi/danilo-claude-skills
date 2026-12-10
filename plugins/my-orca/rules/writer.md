# Rule: who writes the files

The design is done by Opus (high) in a read-only subagent. The files are written by a second, cheaper subagent that only transcribes.

| Tasks in the plan (`TASKS: <n>`) | Writer |
|---|---|
| 5 or fewer | `model: "haiku"` |
| 6 or more | `model: "sonnet"`, `effort: "low"` |

- The writer gets the plan text and the templates, nothing else to decide: no summarising, no rewording, no reordering, no renaming of tasks, no new tasks.
- It writes only `tasks/plan.md` and `tasks/todo.md`.
- A writer that cannot copy something faithfully says so; it does not improvise.
- `scripts/check-plan.sh` is the judge of the result: a `FAIL` goes back to the writer, a wrong plan goes back to the designer.
