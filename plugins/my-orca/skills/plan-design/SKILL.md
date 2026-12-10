---
name: plan-design
description: Design step of /my-orca:plan. Briefs a read-only Opus (high) subagent that reads the code, slices the work into small verifiable tasks, assigns a model and effort to each, and returns the whole plan ending with `TASKS: <n>`. Use when /my-orca:plan reaches the design step, or when a plan must be redone: "design the plan", "replan", "break this into tasks with models".
---

# Design the plan

**Golden rule:** the design is thinking, not writing. One Opus subagent in plan mode returns the plan as text; nobody writes a file yet.

Paths are relative to the plugin root (`../../` from this skill).

## Steps

1. Take `templates/designer-brief.md`, replace `<WORK>` with the user's request and `<PLUGIN_ROOT>` with the real plugin path. Add what the subagent cannot guess: project rules (`CLAUDE.md`, project skills), what must never run (e.g. writes on a shared DB), and any ticket or spec to read.
2. Start it: `Agent(subagent_type: "Plan", model: "opus", effort: "high")`. It is read-only by design.
3. It reads `rules/task-cutting.md`, `rules/models-effort.md` and `rules/orchestrator-instructions.md`, then returns the plan in the shape of `templates/plan.md`.
4. Check the answer before writing: every task has acceptance criteria, verification, dependencies, files and scope; no task is XL; every task has a model and an effort; the orchestrator section is there; the last line is `TASKS: <n>`. Missing pieces go back to the same subagent (`SendMessage`), not patched by you.
5. Next: skill `plan-write`.

## Limits

- No code, no files, no commands that change anything during the design.
- Unknowns that change the plan are listed under *Risks and open questions*, not guessed.
