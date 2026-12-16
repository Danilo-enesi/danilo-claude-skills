# What goes where

| Content | Place |
|---------|-------|
| Mental model, steps, do/don't, output format | `SKILL.md` |
| A rule with detail, criteria, tables, edge cases | `rules/<topic>.md`, cited from the step that needs it |
| A file the agent copies and fills | `templates/` |
| Lookup data too long to read whole | `data/` + a script that returns only the match |
| A check that can be run | `scripts/*.sh` returning PASS/FAIL |

Cite a satellite from the exact step that needs it. A satellite nobody cites is deleted.
Several skills sharing a rule → one `rules/` file, not copies.
