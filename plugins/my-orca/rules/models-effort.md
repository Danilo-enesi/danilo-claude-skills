# Rule: model and effort of each task

Each task of the plan gets a model and an effort by the kind of work. These are the models of the Orca workers that run the plan.

| Kind of work | Model (`--model`) | Typical tasks |
|---|---|---|
| **Thinking**: the answer is not in the code yet, a wrong call is costly | `claude-opus-5-5` (`opus`) | security and access control, auth flows, edge cases, architecture decisions, ambiguous requirements, debugging an unknown cause, reviewing other workers' output, framework internals |
| **Designing logic and structure**: new code whose shape the worker decides | `claude-sonnet-5-5` (`sonnet`) | new controllers, services, requests, model methods, routes, business rules, test suites (choosing what to cover), wiring several files together |
| **Following a pattern**: a sibling already shows how | `claude-haiku-5-5` (`haiku`) | a migration copied from an existing one, labels and translations, config entries, renames, mechanical edits, reading code to report what is there |

Rules of thumb:
- If the spec can say "do it like `<file>`", it is Haiku.
- If the worker decides names, signatures or the split between files, it is Sonnet.
- If the worker must find out *whether* something is safe or correct, or weigh trade-offs, it is Opus.
- A task that mixes kinds takes the highest it needs, or is split so the pattern part goes to Haiku.
- Unsure between two: take the higher one; redoing a cheap worker's wrong output costs more than the model.

## Effort

`low` · `medium` · `high` by the complexity of **that task**, not of the whole plan:

| Effort | When |
|---|---|
| `low` | one file, one obvious change, a sibling to copy |
| `medium` | a few files, some decisions, clear acceptance criteria |
| `high` | many interacting parts, edge cases, security, an unknown to find out |

- Haiku never goes above `medium`.
- `xhigh` and `max` only when the user asked for them.
- Write the effort in the table even if the Orca CLI has no option for it: it goes into the worker's spec (`data/orchestrator-playbook.md`).
