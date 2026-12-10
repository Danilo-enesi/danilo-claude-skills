---
description: Plan a piece of work with Opus (high), write tasks/plan.md and tasks/todo.md with a model and effort per task plus instructions for Orca's orchestrator, stop for approval, then run the plan with Orca's orchestration skill
argument-hint: "<what to plan>"
---

## Golden rule

Plan, write, **stop**. Nothing is implemented until the user approves. Orca's `orchestration` skill runs only in phase 2.

`rules/`, `templates/`, `scripts/` and `data/` are relative to the plugin root (`${CLAUDE_PLUGIN_ROOT}`). The result must be like the one of `agent-skills:plan` (same plan shape, tasks with acceptance criteria, checkpoints, `todo.md` as a checklist), plus the model/effort table and the orchestrator instructions.

## Phase 1: plan and write

1. Work to plan: `$ARGUMENTS`. If empty, ask once what to plan.
2. State of the previous plan: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/prepare.sh"`. It creates `tasks/` and prints `NEW`, `DONE` or `PENDING`. Exit 2 (`PENDING`): same work (the user asked to revise or extend it) → update in place; different work → **stop and ask**, never overwrite (`rules/plan-files.md`).
3. Design (skill `plan-design`): fill `templates/designer-brief.md` and start one subagent
   `Agent(subagent_type: "Plan", model: "opus", effort: "high")`. It reads the code, writes nothing and returns the whole plan, ending with `TASKS: <n>`.
4. Write (skill `plan-write`): a second subagent only transcribes the plan into `tasks/plan.md` and `tasks/todo.md` from `templates/writer-brief.md`. Its model depends on `<n>` (`rules/writer.md`):
   - up to **5 tasks** → `model: "haiku"`;
   - **6 or more** → `model: "sonnet"`, `effort: "low"`.
5. Validate: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/check-plan.sh"`. Fix every `FAIL` (each one points to the rule to read). A `WARN` is fixed or explained.
6. `bash "${CLAUDE_PLUGIN_ROOT}/scripts/status.sh" "awaiting approval"`, then tell the user in a few lines: title, each task with its model and effort, the files written, anything open. **Stop and wait.**

## Phase 2: implement (only after approval)

Approval is a clear go from the user (`rules/approval.md`: *aprobado, dale, empeza, mandale, inicia, continua, adelante, comienza*, or a request to implement it). Then follow skill `plan-run`: set the status to `running`, load Orca's `orchestration` skill, pass it `tasks/plan.md`, and execute the section **Orchestrator instructions** of the plan. A change request is not approval: revise the plan and stop again.
