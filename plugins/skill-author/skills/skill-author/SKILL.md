---
name: skill-author
description: Create a new agent skill, or review an existing SKILL.md, against one checklist. Use when asked to "create/write/draft a skill", "review/audit/improve this skill", "is this skill atomic", "crear/revisar una skill". Not for commands, sub-agents or hooks.
---

# Create or review a skill

**Golden rule:** a skill is a manual for an agent to do ONE task with ONE result. Create and review are the same job: a SKILL.md that passes `rules/checklist.md`.

Paths are relative to the plugin root (`../../` from this skill).

## When

- Use: a new skill is requested, or an existing SKILL.md must be checked or improved.
- Do not use: slash commands, sub-agents, hooks, or editing a skill's subject matter (only its form).

## Steps

1. Detect the mode: no SKILL.md given → **create**; a SKILL.md or path given → **review**.
2. **Create only.** Ask the user which concrete task the skill solves. If it needs an "and also...", propose splitting it into atomic skills (`rules/atomic.md`) and wait for the choice. Confirm what is in and what is out of scope.
3. **Create only.** Copy `templates/SKILL.md` to `skills/<name>/SKILL.md` and fill it. Name and description follow `rules/naming-description.md`; sections follow `rules/anatomy.md`. Detail that does not change the agent's behaviour on every run goes in `rules/` (long rules) or a satellite file (templates, data, scripts), not in the body (`rules/satellites.md`).
4. Run `bash scripts/check-skill.sh <path/to/SKILL.md>`. Fix every FAIL.
5. Go through `rules/checklist.md` by hand for what the script cannot see (atomicity, ambiguity, lines that change nothing).
6. **Review:** do not edit. Report findings in the output format below and ask before applying. **Create:** fix, repeat 4-5 until clean.

## Rules

Do:
- Write imperative instructions an agent follows without interpreting.
- Give an exact criterion for every decision.
- Cut every line that does not change behaviour.

Don't:
- Cover two tasks in one skill.
- Add theory, history or explanations the agent already knows.
- Say the same thing twice in other words.
- Change the subject matter of a reviewed skill; only its form.

## Output format

Create: the path of the new skill, the `check-skill.sh` result, and what you left out of scope.

Review: a table, worst first.

| Line | Checklist item | Problem | Fix |
|------|----------------|---------|-----|

then one line: `pass` or `n findings`. Nothing outside the table and that line.
