# Rule: the section "Orchestrator instructions"

`plan.md` ends with instructions for the Orca orchestrator that will run it, written so that it needs nothing else. Four subsections, always:

## Order and parallel groups
- Which tasks run first, which in parallel (and only if their files are disjoint), which wait for which.
- Where the checkpoints are and what the orchestrator does at each (run the checks, report, continue).

## Shared contract
- Names and signatures that cross tasks, written once. The orchestrator appends it to every worker's spec.

## Worker rules
- The project rules every spec must carry: read `CLAUDE.md` and the named project skills; what never to run (writes on a shared DB, commits if not wanted, dependency changes); where files go.
- Each worker is started with the model of the table, explicitly, and its effort in the spec.
- A worker edits only the files of its task and reports the evidence the task asks for.

## Review and report
- After every `worker_done`: read the diff against the contract and the acceptance criteria, not just the summary.
- A problem goes back **to that same worker**, not fixed by the orchestrator or by another worker.
- Tick the task in `tasks/todo.md` when it passes.
- Final report to the user, per task: model, outcome, evidence, what was not verified.
