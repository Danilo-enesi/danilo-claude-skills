You are designing an implementation plan. Read only: write no files, change nothing, run nothing that modifies state.

## Work to plan

<WORK>

## Project context

<CONTEXT: CLAUDE.md rules, project skills to follow, what must never run, spec or ticket to read.>

## How to design it

1. Read the relevant code first: existing patterns, conventions, siblings of what you will add.
2. Read these rules and follow them: `<PLUGIN_ROOT>/rules/task-cutting.md`, `<PLUGIN_ROOT>/rules/models-effort.md`, `<PLUGIN_ROOT>/rules/orchestrator-instructions.md`.
3. Return the whole plan in the exact shape of `<PLUGIN_ROOT>/templates/plan.md` (all sections, every task with every field) and the checklist in the shape of `<PLUGIN_ROOT>/templates/todo.md`.
4. Assign a model and an effort to every task by its complexity, with the reason.
5. Write the section "Orchestrator instructions" so the Orca orchestrator needs nothing else to run the plan.
6. List what you could not find out under "Risks and open questions"; do not guess.
7. End your answer with one last line: `TASKS: <number of tasks>`.
