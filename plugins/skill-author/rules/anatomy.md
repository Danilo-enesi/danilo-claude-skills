# Anatomy of a skill

Required, in this order:

1. Frontmatter: `name`, `description`.
2. `# Title` + one line `**Golden rule:** ...` (the mental model).
3. When: use / do not use, as limits.
4. `## Steps`: short numbered list, imperative. One decision = one exact criterion.
5. `## Rules`: `Do:` and `Don't:` lists. Only what Steps do not already say.
6. `## Output format`: how the final result looks. Never just "done".
7. Example: optional, one, minimal, only if the instructions cannot say it.

Limits:
- Body under ~60 lines. Longer → move rules to `rules/`, artifacts to `templates/`, data to `data/`.
- Steps at most ~8. More → the skill is probably two skills.
- Paths in the body are relative to the plugin root; say so once.
