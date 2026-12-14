---
name: plan-run
description: Phase 2 of /my-orca:plan. When tasks/plan.md says "Status - awaiting approval" and the user approves it (aprobado, dale, empeza, mandale, inicia, continua, adelante, comienza, approved, go ahead, start, or a request to implement it), run the plan with Orca's orchestration skill following the plan's own orchestrator instructions. Not for other plans or other "go" messages.
---

# Run the approved plan

**Golden rule:** the plan already says how to run it. Load Orca's `orchestration` skill, hand it the plan, follow the plan's section **Orchestrator instructions**.

Paths are relative to the plugin root (`../../` from this skill).

## Steps

1. Check there is something to run: `tasks/plan.md` exists and its line `Status:` is `awaiting approval`. If it is not, say so and ask; do not guess which plan the user means.
2. Check the message is an approval (`rules/approval.md`). A change request ("ok but change X") is not: revise the plan, validate it, stop again.
3. `bash scripts/status.sh "approved"`, then `running` when the first worker starts.
4. Load the Orca `orchestration` skill (Skill tool) and pass it `tasks/plan.md`. Start each worker with the model of the plan's table, passed explicitly; the effort goes where the CLI accepts it, otherwise in the worker's spec (`data/orchestrator-playbook.md`).
5. Follow the plan's **Orchestrator instructions**: order, parallel groups, shared contract, worker rules, review and report.
6. After each `worker_done`: read the diff, check it against the contract, tick the task in `tasks/todo.md`. A problem goes back to that same worker.
7. When all tasks and checkpoints are ticked: `bash scripts/status.sh "done"` and write the final summary in the terminal (`rules/orchestrator-instructions.md`, Review and report): what was done in plain words, one line per task (model, outcome, evidence), files changed, what was not verified and what is left to the user. If the run stops before the end, write it anyway, saying where it stopped and why.

## Limits

- Never start workers while the status is `awaiting approval`.
- Do not change the plan while running; a needed change goes to the user first.
