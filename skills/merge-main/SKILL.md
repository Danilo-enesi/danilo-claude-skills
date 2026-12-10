---
name: merge-main
description: "Merge the branch of a git worktree into main in the main checkout of a Laravel project (campo-dei-fiori style: worktrees branched from main, commits straight on main) and bring that checkout up to date with the commands the change needs: composer install, migrate, ln:upd, optimize. It never runs tests, never pushes and never clears caches. Use when the work of a worktree (branch like Danilo-enesi/CDF-123) has to land on main: «merge-main», «merge into main», «bring the worktree to main», «align main after the merge», «mergia su main», «porta il worktree su main», «chiudi il ticket su main»."
---

# merge-main

Brings the worktree's branch into `main` and aligns the main checkout (code, dev DB, cache). **It does not run the
tests**: if they are needed, the user runs them.

## Golden rules

- The merge happens **in the main checkout** (the first entry of `git worktree list`), with `git -C <MAIN>`. The
  worktree keeps its branch.
- **Never push**, never `--force`, never `reset --hard`, never `git stash` (the stash stack is shared between
  worktrees), never `--no-verify`. Push only if the user explicitly asks.
- **Cache: only `php artisan optimize`.** Never `optimize:clear`, `cache:clear`, `config:clear`, `route:clear`,
  `view:clear`.
- **Never** `migrate:fresh`, `migrate:rollback`, `db:wipe`, nor seeders (unless explicitly asked).
- **No tests** and no formatter runs: no `artisan test`, no `pest`, no `pint`.
- **The `tasks/` folder never goes to main.** It holds the planning files of the ticket (`tasks/plan.md`,
  `tasks/todo.md`) and must not end up committed by mistake. The skill neither stages, commits nor deletes it, and
  refuses to merge a branch that carries it (see step 2).
- **Stop at the first error**: do not go on with the next commands; report what failed and the state main is left in.
- `artisan` and `composer` run **from `<MAIN>\private`** (the Laravel folder of the main checkout). The Dunebox `php`
  shim picks the PHP version (8.3) from the host of that checkout; from the worktree it would use 8.2 and fail, and it
  would read the worktree's `.env`.

## Procedure

### 1. Context and preconditions

```powershell
git rev-parse --abbrev-ref HEAD          # BRANCH: the worktree's branch (e.g. Danilo-enesi/CDF-131)
git worktree list --porcelain            # MAIN: the first worktree, e.g. C:/devProjects/campo-dei-fiori
git status --short                       # worktree
git -C <MAIN> branch --show-current      # must be "main"
git -C <MAIN> status --short             # main checkout
```

- `BRANCH` is already `main`, or equals the main checkout's branch: **stop**, nothing to merge.
- **Worktree with uncommitted changes** (tracked files, or new files that are not ignored): **stop**. List the files
  and suggest the `commit-to-main` skill first; do not commit on your own. **Exception: an untracked `tasks/` folder
  is not a blocker** (it is not part of any commit, so it cannot reach main): leave it alone, neither committed nor
  deleted, and when suggesting `commit-to-main` tell the user to leave `tasks/` out of the commits. Any other file
  that does not belong in the merge is reported to the user, neither committed nor deleted.
- The main checkout **must be on `main`**. If it is not: stop.
- The main checkout may hold **unrelated** uncommitted changes (e.g. `.dunebox/config.json`): do not touch them, do
  not stash them, and mention them in the report. If one of them touches the files of the merge, git refuses the
  merge: stop and report.
- `git -C <MAIN> log --oneline main..BRANCH` lists the commits that will come in. Empty list: stop («nothing to
  merge»).

### 2. What changed (decides which commands are needed)

```powershell
git -C <MAIN> diff --name-only main...BRANCH
```

**`tasks/` guard (before any merge).** If any path in that list starts with `tasks/` (also check
`git -C <MAIN> log --oneline main..BRANCH -- tasks` for commits that add and later remove it), **stop without
merging**: some commit of the branch carries the planning files. Show the offending files/commits and the way out,
but do not apply it yourself:

```powershell
git rm -r --cached tasks          # in the worktree: untrack it, the files stay on disk
git commit -m "Toglie tasks/ dal branch"
```

If `tasks/` is only in older commits of the branch (added then removed), the merge would still bring the history
but not the files: tell the user and let them decide whether to squash/rewrite the branch. Once the branch is clean,
run the skill again.

From the list derive these flags:

| Flag | On when it changes | Linked command |
|---|---|---|
| `composer` | `private/composer.json` or `private/composer.lock` | `composer install` |
| `migrations` | `private/database/migrations/*` | `php artisan migrate --force` |
| `ln` | `private/app/Console/Commands/Utility/ln_upd.php` | `php artisan ln:upd` |
| `frontend` | `package.json`, `package-lock.json`, `webpack.mix.js`, `vite.config.js`, sources under `private/resources/` | **not run**: tell the user `npm run build` / `npm run dev` is needed |

`optimize` **always** runs (last step).

### 3. Merge into main

```powershell
git -C <MAIN> merge --ff-only BRANCH
```

- If a fast-forward is not possible (main moved in the meantime): `git -C <MAIN> merge --no-edit BRANCH`. The automatic
  message is fine; if the session instructions ask for an attribution line, add it to the merge commit message.
- **Conflicts**: `git -C <MAIN> merge --abort`, list the conflicting files and stop. Do not resolve them on your own.
- After the merge: `git -C <MAIN> log --oneline -5` for the report, and verify that main still has no `tasks/`:
  `git -C <MAIN> ls-files tasks` must print nothing. If it does, report it loudly and do not go on with step 4.

### 4. Alignment (in the main checkout, in this order, only if the flag is on)

Run from `<MAIN>\private`:

1. **`composer`** → `composer install --no-interaction`. Never `composer update`.
2. **`migrations`** → first `php artisan migrate:status --pending` and put the list in the report; then
   `php artisan migrate --force --no-interaction`. If some pending migrations do **not** come from this branch (they
   arrived with other merges), say so: they are about to run too.
3. **`ln`** → `php artisan ln:upd`. It is idempotent (`addResourcesLangs`): it does not duplicate existing labels.
4. **`optimize`** (always) → `php artisan optimize`. Rebuilds the config, route and event caches; it is the only cache
   command allowed.

A flag that is off is skipped and shown as «not needed» in the report.

### 5. Final report — ALWAYS a table

| Step | Outcome | Detail |
|---|---|---|
| `tasks/` guard | clean / blocked | no `tasks/` in the branch's diff; main has no `tasks/` after the merge |
| Merge `BRANCH` → `main` | ok / failed | fast-forward or merge commit, last hash |
| `composer install` | run / not needed | |
| `migrate` | run / not needed | migrations applied |
| `ln:upd` | run / not needed | |
| `optimize` | run | |
| Frontend | to do by hand / not needed | `npm run build` if required |
| Tests | **not run** (by design) | |

After the table: remind that **main was not pushed** and that the worktree and its branch **were not removed** (the
user / Orca handles them). Mention any unrelated changes left in the main checkout.

## What NOT to do

- ❌ Run tests or formatters.
- ❌ `optimize:clear` / any `*:clear`, `migrate:fresh|rollback`, `db:wipe`.
- ❌ `git push`, `--force`, `reset --hard`, `stash`, `--no-verify`.
- ❌ Commit on the user's behalf what is left uncommitted in the worktree.
- ❌ Let `tasks/` reach main: no staging it, no merging a branch that carries it, and no deleting the folder either.
- ❌ Resolve merge conflicts without asking.
- ❌ Run `artisan`/`composer` from the worktree (PHP 8.2, the worktree's `.env` and DB).
- ❌ Delete the worktree or the branch after the merge.
