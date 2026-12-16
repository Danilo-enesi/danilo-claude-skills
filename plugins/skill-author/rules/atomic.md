# Atomic: one skill = one task = one result

Split when any is true:
- The description needs "and" / "also" between two results.
- Steps contain a branch that leads to a different final artifact.
- Two different triggers would activate it for unrelated reasons.
- Steps exceed ~8.

Do not split when the branch only changes an input (create vs review of the same artifact is one result: a SKILL.md that passes the checklist).

When splitting: one skill per result, shared detail in `rules/`, an entry-point skill only if the order matters.
