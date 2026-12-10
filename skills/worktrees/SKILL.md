---
name: worktrees
description: "How to work on a Laravel project from a git worktree (also an Orca or Claude Code one) that shares the dev DB and the vendor folder with the main checkout: build a vendor with one link per package and copy .env, run the PHP version the project needs, never run migrate or data-changing commands on the shared DB, and test a new migration with test-migration.php (up() then always down(), DB checked identical). Use when starting work in a worktree, before running artisan or tests there, and before trying a migration: «worktree», «git worktree add», «link the vendor», «test the migration», «artisan fails in the worktree»."
---

# Working in a Laravel worktree

**Golden rule: a worktree shares the dev DB (through the copied `.env`) and `vendor/` with the main checkout, and other
sessions may be working on main at the same time. Nothing done in a worktree may leave the shared DB or main's vendor
changed.**

Names used below: `$main` is the Laravel folder of the main checkout (the one with `artisan`, the first path of
`git worktree list`, maybe a subfolder such as `private/`) and `$wt` the same folder inside the worktree.

## 1. Setup (once per worktree)

A new worktree has no `vendor/` and no `.env` (both are gitignored). Do **not** `composer install` (slow, and a second
vendor drifts from main's) and do **not** link the whole `vendor`: PHP resolves links in `__DIR__`, Composer's
`$baseDir` would point at main, and the project's own PSR-4 namespaces would load main's code, not the worktree's.
Build a real `vendor/` with **one link per package** and real copies of `composer/`, `bin/`, `phpunit/` (its binary
finds `autoload.php` through `__DIR__`) and `autoload.php`.

PowerShell (links are junctions, which need no admin rights):

```powershell
$main='C:\path\to\main\app'; $wt="$PWD\app"   # the Laravel folders; both are the repo root if artisan lives there
New-Item -ItemType Directory -Force "$wt\vendor" | Out-Null
Copy-Item "$main\.env" "$wt\.env"
Copy-Item "$main\vendor\autoload.php" "$wt\vendor\autoload.php"
foreach ($d in Get-ChildItem "$main\vendor" -Directory) {
  if (@('composer','bin','phpunit') -contains $d.Name) { robocopy $d.FullName "$wt\vendor\$($d.Name)" /E /NFL /NDL /NJH /NJS /NP | Out-Null }
  else { New-Item -ItemType Junction -Path "$wt\vendor\$($d.Name)" -Target $d.FullName | Out-Null }
}
```

robocopy's exit code 1 means "files copied", not an error.

Bash (macOS, Linux, WSL):

```bash
main=/path/to/main/app; wt=$PWD/app
mkdir -p "$wt/vendor" && cp "$main/.env" "$wt/.env" && cp "$main/vendor/autoload.php" "$wt/vendor/"
for d in "$main"/vendor/*/; do n=$(basename "$d")
  case $n in composer|bin|phpunit) cp -R "$d" "$wt/vendor/$n";; *) ln -s "${d%/}" "$wt/vendor/$n";; esac
done
```

Check that the worktree's code is the one loaded (the printed path must be inside the worktree), with any class of the
project's own code:

```bash
php -r 'require "vendor/autoload.php"; echo (new ReflectionClass(App\Models\User::class))->getFileName();'
```

## 2. PHP and artisan

- Use the PHP version the project asks for (`require.php` in `composer.json`, the one main runs). A version manager or a
  shim may pick a different default inside a worktree folder: call the right `php` binary by its full path.
- If a test subprocess misses extensions (e.g. mbstring), point `PHPRC` to the `php.ini` main uses.
- Run `artisan test` from the Laravel folder: it calls `vendor/phpunit/phpunit/phpunit` relative to the cwd.
- Never run composer write commands (`require`, `update`, `install`, `remove`): through the links they change main's
  vendor. Dependency changes are made in main.
- Never `optimize` / `config:cache` / `route:cache`: tests on a cached config ignore `phpunit.xml` and hit the real DB.

## 3. The shared DB: no migrate

Never run `migrate`, `migrate:rollback`, `migrate:fresh`, `db:seed`, or any custom command that leaves schema or shared
data changed. Write the migration (and the seeders or data commands the change needs), leave them unapplied, and say
they apply when the branch is merged into main. Tests that use `DatabaseTransactions` are fine when they don't need the
new schema; never `RefreshDatabase` / `migrate:fresh` based ones on the shared DB.

For a worktree that really needs its own schema, give it its own database (change `DB_DATABASE` in the worktree's
`.env`, create it, migrate it): then nothing here applies, only section 2.

## 4. Testing a migration anyway

A new migration is still tested, and **always reverted, whether it passes or fails**:

1. `php artisan migrate --pretend --path=database/migrations/<file>.php` to read the SQL without running it.
2. `php <skill-dir>/test-migration.php [--tables=a,b] <migration-file>...` (from the worktree; `<skill-dir>` is the folder
   of this skill, shown when it loads).

The script runs every `up()` in order, then **always** every `down()` in reverse order in a `finally`, rolls back what
is left, and compares every column of every table plus the row count of `migrations` and of the tables in `--tables`
(pass the ones the migration seeds: roles, permissions, settings...) before and after. It does not touch the
`migrations` table.

**Tests that need the new schema** run inside the same window, once the user agreed to run them here: everything after
`--` is a command run between the `up()`s and the `down()`s (it gets the environment from before Laravel's bootstrap,
otherwise the `.env` `APP_ENV=local` beats `phpunit.xml` and every POST fails with 419):

```bash
php <skill-dir>/test-migration.php database/migrations/<file>.php -- 'php artisan test --compact'
```

The exit is 1 when the command fails, even if the DB was restored.

- **The transaction alone does not undo a migration**: MySQL commits DDL (`CREATE`/`ALTER`/`DROP`) implicitly. The
  real undo is `down()`, so the test also proves `down()` is complete.
- Exit 3: refused (no file, no `artisan`, or the migration is already applied: its `down()` would drop real tables).
- Exit 0: up and down OK, DB identical. Exit 1: up or down failed, but the DB is identical. Exit 2: **DB not
  restored**: the output lists the leftovers; fix them by hand at once (main is using this DB) and tell the user.
- `down()` must survive a half-done `up()`: use `dropIfExists`, and `hasColumn` before dropping columns.
- Run the test once the migration is final, not in a loop: while it runs, main sees the new schema for a moment.
- Only migrations that create or alter **new** objects are safe this way. A migration that drops or rewrites an
  existing column loses its data even if `down()` recreates the column: ask the user before testing one of those.

## 5. Known limits of a worktree

- **Absolute paths in the shared DB or config.** Anything stored as an absolute path (a theme or upload path in a
  settings table, a hardcoded storage path) points to main, so the worktree renders or writes main's files. Tests of
  those parts in a worktree mix the worktree's code with main's files: a failure there can come from main's
  uncommitted work. `view:clear` does not help.
- **Shared DB state.** Roles, permissions, settings and any seeded data are whatever main and the other branches have
  migrated, so tests that depend on them may fail for reasons outside the branch.
- **Telling your failures from existing ones**: run the failing tests on a clean `HEAD` in a temporary
  `git worktree add --detach <temp-folder>/baseline HEAD`, set up as in section 1. To remove it on Windows, first
  delete every vendor junction **without recursion** (`cmd /c rmdir <junction>`, never `rmdir /s` or
  `Remove-Item -Recurse` on a junction: that deletes main's vendor), then `git worktree remove --force` (if it fails
  on long paths: `cmd /c rmdir /s /q "\\?\<folder>"` once the junctions are gone, then `git worktree prune`). On
  POSIX, `rm` the symlinks (never `rm -r` through them) before removing the worktree.
