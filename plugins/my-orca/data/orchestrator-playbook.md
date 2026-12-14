# Playbook: running a plan with Orca's orchestrator

Detailed reference for the skill `plan-run`. Read it when you run an approved plan; the plan itself carries the short version in its section "Orchestrator instructions". The exact CLI syntax belongs to Orca's `orchestration` skill (and its `references/`): load it, do not copy flags from here.

## Lifecycle

1. **Before**: `Status: approved`. Read the whole plan once: table of models, shared contract, order.
2. **Start workers** with Orca's `orchestration` skill (`orca orchestration worker-start`). For every worker:
   - pass `--model` explicitly, taken from the table (never the default);
   - effort: use the CLI option if `worker-start --help` shows one; otherwise write it at the top of the spec ("Effort: medium: ...");
   - the spec is self-contained (below).
   Several workers at once only if the plan says they are parallel; up to about 4, started from one shell command.
3. **While they run**: do not edit the files of a running worker.
4. **On every `worker_done`**: read the diff, not the summary; check the acceptance criteria and the shared contract; run the verification of the task.
5. **A problem**: send it back to the same worker (`orca orchestration send --to dispatch:<id>`) with the exact line or behaviour that is wrong. Not fixed by you, not by another worker.
6. **A task that passes**: tick it in `tasks/todo.md`.
7. **Checkpoints**: stop at each one, run its checks, tell the user briefly, continue.
8. **Tests last**: one worker after the implementation workers, allowed to fix the root cause of a failing test in the others' code and to say so.
9. **End**: `Status: done`, then the final summary in the terminal (`rules/orchestrator-instructions.md`, Review and report). A run that stops early gets it too, with where and why.

## A worker's spec (the shape)

```
Effort: <low|medium|high>
Goal: <one sentence>
Read first: <files, project rules (CLAUDE.md, named skills)>
Change: <what to do; "like <sibling file>" for Haiku tasks>
Only edit: <the files of this task>
Shared contract: <names and signatures that cross tasks>
Never: <what must not run: shared DB writes, commits, dependency changes...>
Done when: <acceptance criteria> and the evidence to report (<commands, list>)
```

## When something goes off the plan

- A worker needs a file that belongs to another task → stop, tell the user, change the plan (status back to `awaiting approval`), do not let two workers share a file.
- A model turns out too weak for its task (wrong output twice) → raise it one level for the rerun and say so in the report.
- A needed change in the contract → stop the affected workers, update the contract, tell the user.
