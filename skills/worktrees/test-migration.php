<?php

/**
 * Runs migrations' up() and then ALWAYS their down() (reverse order) on the DB of the app's .env, and proves the DB is
 * back as it was. Optionally runs a command (the tests) while the new schema exists. Without a command the migrations
 * run inside a transaction, but MySQL commits DDL implicitly, so that only covers pure-DML migrations: the real undo is
 * down().
 *
 * Usage (from the worktree, its root or the Laravel folder):
 *   php <skill-dir>/test-migration.php [--tables=a,b] <migration>... [-- <command run between up and down>]
 *
 * --tables: tables whose row count must be the same before and after, besides `migrations` (e.g. the ones a migration
 * seeds: roles, permissions...). Every column of every table is always compared.
 * The Laravel folder is the current one if it holds `artisan`, else the first subfolder that does (e.g. `private/`).
 */

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

$app = null;
foreach (array_merge([getcwd()], glob(getcwd().'/*', GLOB_ONLYDIR) ?: []) as $directory) {
    if (is_file($directory.'/artisan')) {
        $app = $directory;
        break;
    }
}
$usage = 'Usage: php '.__FILE__." [--tables=a,b] <migration>... [-- <command>]\n";
if ($app === null) {
    fwrite(STDERR, "No artisan file in the current folder or its subfolders.\n".$usage);
    exit(3);
}

// The command gets the environment from before the bootstrap: Laravel putenv()s .env (APP_ENV=local), which would
// beat phpunit.xml's non-forced <env> and turn on CSRF, mail, etc. in the tests
$cleanEnvironment = getenv();
$separator = array_search('--', $argv, true);
$command = $separator === false ? '' : implode(' ', array_slice($argv, $separator + 1));
$arguments = array_slice($argv, 1, $separator === false ? null : $separator - 1);

$countTables = ['migrations'];
$paths = [];
foreach ($arguments as $argument) {
    if (str_starts_with($argument, '--tables=')) {
        $countTables = array_merge($countTables, array_filter(explode(',', substr($argument, 9))));
    } else {
        $paths[] = $argument;
    }
}
$files = array_map('realpath', $paths);
if (! $files || in_array(false, $files, true)) {
    fwrite(STDERR, $usage);
    exit(3);
}

require $app.'/vendor/autoload.php';
$laravel = require $app.'/bootstrap/app.php';
$laravel->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

$snapshot = function () use ($countTables): array {
    $columns = DB::select('SELECT table_name, column_name, column_type, is_nullable FROM information_schema.columns WHERE table_schema = DATABASE() ORDER BY table_name, column_name');
    $counts = [];
    foreach ($countTables as $table) {
        $counts[$table] = Schema::hasTable($table) ? DB::table($table)->count() : null;
    }

    return [array_map(fn ($c) => implode('|', (array) $c), $columns), $counts];
};

// an applied migration would fail up() and then lose real tables in down()
foreach ($files as $file) {
    if (DB::table('migrations')->where('migration', basename($file, '.php'))->exists()) {
        fwrite(STDERR, 'Refused: '.basename($file)." is already applied on this DB.\n");
        exit(3);
    }
}

$migrations = array_map(fn (string $file) => [basename($file), require $file], $files);
[$columnsBefore, $countsBefore] = $snapshot();
$ok = true;
$commandExit = null;
$applied = [];

// a command runs in another process: an open transaction would hide pure-DML changes from it
if ($command === '') {
    DB::beginTransaction();
}
try {
    foreach ($migrations as [$name, $migration]) {
        $applied[] = [$name, $migration];
        $migration->up();
        echo "up() {$name}: OK\n";
    }
    if ($command !== '') {
        echo "Running: {$command}\n";
        $process = proc_open($command, [STDIN, STDOUT, STDERR], $pipes, null, $cleanEnvironment);
        $commandExit = is_resource($process) ? proc_close($process) : 1;
        echo "Command exit: {$commandExit}\n";
    }
} catch (Throwable $e) {
    $ok = false;
    echo "up() {$name}: FAILED - ".$e->getMessage()."\n";
} finally {
    foreach (array_reverse($applied) as [$name, $migration]) {
        try {
            $migration->down();
            echo "down() {$name}: OK\n";
        } catch (Throwable $e) {
            $ok = false;
            echo "down() {$name}: FAILED - ".$e->getMessage()."\n";
        }
    }
    try {
        while (DB::transactionLevel() > 0) {
            DB::rollBack();
        }
    } catch (Throwable) {
        // the DDL already committed the transaction: nothing left to roll back
    }
}

[$columnsAfter, $countsAfter] = $snapshot();
$added = array_diff($columnsAfter, $columnsBefore);
$removed = array_diff($columnsBefore, $columnsAfter);
$countDiff = array_filter($countsAfter, fn ($count, $table) => $count !== $countsBefore[$table], ARRAY_FILTER_USE_BOTH);

if ($added || $removed || $countDiff) {
    echo "DB NOT RESTORED - fix it by hand now, other checkouts share this DB:\n";
    foreach ($added as $column) {
        echo "  + {$column}\n";
    }
    foreach ($removed as $column) {
        echo "  - {$column}\n";
    }
    foreach ($countDiff as $table => $count) {
        echo "  {$table}: {$countsBefore[$table]} -> {$count} rows\n";
    }
    exit(2);
}

echo "DB restored: schema and row counts identical.\n";
exit($ok && in_array($commandExit, [null, 0], true) ? 0 : 1);
