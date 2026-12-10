# Rule: stop and wait for approval

After writing, the command **stops**. It does not start workers, edit code or run the plan. It shows a short summary (title, tasks with model and effort, files written, open points) and waits.

## What is approval

A clear go: *aprobado, dale, empeza, mandale, inicia, continua, adelante, comienza*, or the equivalent in other languages (approved, go ahead, start, avanti, vai), or a direct request to implement the plan.

## What is not

- A question about the plan: answer it, keep waiting.
- A change request ("ok, but change X", "add a task for Y"): revise the plan, validate it, stop again.
- Silence, or a go that refers to something else: ask which plan.

Approval only counts for a plan whose `Status:` is `awaiting approval`. If there is none, say so.
