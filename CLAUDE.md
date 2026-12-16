# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

This repo is a Claude Code **marketplace** that distributes eight plugins (the eighth, `skill-author` with source `./plugins/skill-author`, is one skill to create or review a skill, with `rules/`, `templates/` and `scripts/check-skill.sh`; the seventh, `my-orca` with source `./plugins/my-orca`, is the `/my-orca:plan` command with 3 short skills, `rules/`, `templates/`, `scripts/` and `data/`, same pattern as `master-front`; the sixth, `session-title` with source `./plugins/session-title`, holds only a hooks.json + script and a command, meant to be installed on the staging server only; the fifth, `repo-deck` with source `./mods/repo-deck`, is a Claude Code mod — a hooks module drawing a terminal pane, versioned in its own `plugin.json`; the fourth, `php-upgrade` with source `./plugins/php-upgrade`, has the same layout as `prod-to-local` plus `lib/` and `templates/`, and a project-scoped guard hook that self-gates on `_migration/config.sh`). `.claude-plugin/marketplace.json` lists them: `danilo-claude-skills` with source `./` (the repo root; metadata in `.claude-plugin/plugin.json`), `pdf-design` with source `./plugins/pdf-design` (its own `.claude-plugin/plugin.json`, `skills/`, `README.md`), and `prod-to-local` with source `./plugins/prod-to-local` (same layout plus `scripts/`, `remote/`, `hooks/`, `tests/`). The root plugin only loads the root `skills/`, so they never mix. A self-contained group of related skills goes in its own plugin under `plugins/<name>/`; bump that plugin's own version on changes. There is no build, lint, or test tooling — this is a content repo of Claude Code skills/commands/agents, not application code.

## Structure

```
danilo-claude-skills/
├── .claude-plugin/
│   ├── marketplace.json   ← marketplace definition, lists the plugin
│   └── plugin.json        ← plugin metadata (bump version on changes)
├── skills/                ← skills (SKILL.md + resources)
├── commands/              ← slash commands (*.md)
├── agents/                ← sub-agents (*.md)
├── hooks/                 ← hooks.json + scripts (active wherever the plugin is enabled)
├── mods/                  ← Claude Code mods (repo-deck pane + mod-kit template/scripts), loaded by no plugin
├── plugins/
│   ├── pdf-design/        ← separate plugin: PDF design comprehension (skills + Python scripts, all English)
│   ├── master-front/      ← separate plugin: Master front scaffolding + manual (atomic skills in Italian, rules/, templates/, bash checks, bots/ with the instructions of the Orca bot Front Master)
│   ├── my-orca/           ← separate plugin: /my-orca:plan, plan with Opus, files in tasks/, run with Orca's orchestration (skills, rules/, templates/, scripts/, data/, all English)
│   ├── php-upgrade/       ← separate plugin: step-by-step PHP 7.x → 8.x upgrade of legacy Master 7 sites (bash/PHP scripts, guard hook, templates)
│   ├── skill-author/      ← separate plugin: create/review an agent skill (one skill, one checklist, rules/, template, check script)
│   ├── session-title/     ← separate plugin: session names with the user prefix (staging server only)
│   └── prod-to-local/     ← separate plugin: copy a site from a production server to this PC (bash scripts, DPAPI vault, all English)
└── README.md
```

Most of the current skills are domain knowledge for the **Master Laravel Enesi** CMS ecosystem (`master-core-fields`, `master-code-review`, `master-page-content`, `template-to-blade`; the front rules live in the `master-front` plugin), plus two meta/workflow skills for orchestrating Claude Code itself (`project-manager`, `subagent-empowerment`).

## Language convention

- Repo documentation (README, commit messages, notes): **Italian**.
- Skill definitions (`SKILL.md` — name, `description`, and body content): **English**, per Claude Code convention, since the `description` is what the model reads to decide whether to activate the skill and English keeps it consistent with the rest of the ecosystem.

## Adding a new skill

1. Create `skills/<skill-name>/SKILL.md` with `name` and `description` frontmatter **in English**. The `description` is the activation trigger the model matches against — make it specific about when to fire (typical trigger phrases) and, if relevant, what the skill explicitly does *not* do.
2. Add any supporting resources in the same folder.
3. Bump the version in `.claude-plugin/plugin.json`.
4. Commit + push.

## master-front and the Orca bot Front Master

The Orca bot **Front Master** (`~/.orca/bots/front-master/`) reviews, answers and analyses the front with the master-front rules and, when the owner asks, edits the plugin itself and commits to master like any session (so `git pull` before editing master-front). Its `SOUL.md` in Orca only points to `plugins/master-front/bots/front-master/SOUL.md`, which holds its real instructions. Every commit that adds, renames or removes a master-front skill, rule or script, or changes what one covers, updates that file in the same commit. Check that everything it cites still exists:

```bash
cd plugins/master-front && grep -oE "rules/[a-z0-9-]+\.md|scripts/[a-z0-9._-]+\.(sh|py)|data/[a-z-]+\.md" bots/front-master/SOUL.md | sort -u | while read f; do [ -e "$f" ] || echo "MISSING $f"; done
```

## Adding a command or sub-agent

- Commands: `commands/<name>.md`
- Sub-agents: `agents/<name>.md`
- Hooks: register in `hooks/hooks.json` (script via `${CLAUDE_PLUGIN_ROOT}/hooks/...`). The plugin is enabled globally, so a hook must self-gate on the project (e.g. `block-lang-edits.sh` exits 0 unless `ln_upd.php` exists).

## Skill authoring conventions observed in this repo

- State a one-line "regola d'oro" / mental model near the top of the skill body before going into detail.
- Read-only / analysis-only skills (e.g. `master-code-review`) explicitly say in their description that they only report findings and never write or modify code — preserve that distinction when editing them.
- Skills scoped to the Master Laravel Enesi framework assume familiarity with its module/config.php/Field/Blade conventions; don't genericize them into framework-agnostic advice.
