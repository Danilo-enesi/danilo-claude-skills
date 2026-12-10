# Rule: how the work is cut into tasks

Same method as `agent-skills:plan`, plus what workers running in parallel need.

## Shape

- **Vertical slices**: one complete path per task (schema + logic + UI of one thing), not "all the database, then all the API".
- Each task leaves the system working and can be verified alone.
- Sizes: XS (1 file), S (1-2), M (3-5), L (5-8), **XL (8+): too big, split it**. Also split when it has more than 3 acceptance criteria, touches two independent subsystems, or has "and" in the title.
- Order by dependencies, foundations first, high-risk tasks early (fail fast).
- A **checkpoint** after every 2-3 tasks (tests pass, build clean, the flow works).
- Tests are a task of their own, **last**: one worker after the implementation workers report, allowed to fix the root cause of a failing test in the others' code and to say so.

## Every task has

Description, acceptance criteria (specific, testable), verification (the commands or checks that prove it), dependencies (task numbers or "None"), files it touches, scope (XS-L), model and effort (`models-effort.md`).

## So parallel workers do not collide

- **Disjoint files**: each task lists the only files its worker may edit; two tasks that run together never share a file.
- **A shared contract** for whatever crosses tasks (class and method names and signatures, route names, column names, translation keys), written once in the plan and appended to every worker's spec.
- **Self-contained specs**: goal, files to read first, the change, the project's constraints (`CLAUDE.md`, project skills, what never to run) and the evidence that proves it is done.
- Up to about 4 workers at once.
