# Plan: Export invoices as CSV

Status: awaiting approval
Request: Customers can download their invoices of a year as a CSV file from the account area.

## Overview

A logged-in customer picks a year in the account area and downloads a CSV with one row per invoice. The export is a service class used by one controller action; a feature test covers access and content.

## Architecture Decisions

- A service class `InvoiceCsvExporter` builds the CSV (streamed), so the controller stays thin and the logic is testable alone.
- The route lives in the existing `account` group, so authentication and locale come for free.

## Tasks

### Task 1: Add the translation keys

**Description:** Labels for the export button and the CSV column headers, in every front language, copied from a sibling section.

**Acceptance criteria:**
- [ ] The keys exist in every front language file.

**Verification:**
- [ ] `php -l` on each edited file passes.

**Dependencies:** None

**Files:**
- `lang/it/account.php`
- `lang/en/account.php`

**Estimated scope:** S

### Task 2: Exporter service

**Description:** `InvoiceCsvExporter::download(User $user, int $year)` returns a streamed CSV response with a header row and one row per invoice of that user and year.

**Acceptance criteria:**
- [ ] Only the invoices of the given user and year are exported.
- [ ] Values with commas or quotes are escaped.

**Verification:**
- [ ] `php artisan test --filter=InvoiceCsvExporterTest` passes.

**Dependencies:** 1

**Files:**
- `app/Services/InvoiceCsvExporter.php`

**Estimated scope:** M

### Task 3: Controller action and route

**Description:** `GET /account/invoices/export?year=` in the account group, calls the exporter for the authenticated user; validates the year.

**Acceptance criteria:**
- [ ] A guest is redirected to login.
- [ ] An invalid year returns a validation error.

**Verification:**
- [ ] `php artisan route:list --path=account/invoices/export` shows the route.

**Dependencies:** 2

**Files:**
- `app/Http/Controllers/Account/InvoiceExportController.php`
- `routes/web.php`

**Estimated scope:** S

### Checkpoint after Tasks 1-3
- [ ] The route answers with a CSV for a logged-in customer.
- [ ] No file outside the listed ones changed.

### Task 4: Feature tests

**Description:** Tests for access control, year validation and the content of the CSV, including another user's invoices that must not appear.

**Acceptance criteria:**
- [ ] A customer never gets another customer's invoices.

**Verification:**
- [ ] `php artisan test --filter=InvoiceExport` passes.

**Dependencies:** 3

**Files:**
- `tests/Feature/InvoiceExportTest.php`

**Estimated scope:** M

### Checkpoint after Task 4
- [ ] All new tests pass and the existing suite still does.

## Model and effort per task

| Task | Model | Effort | Why |
|---|---|---|---|
| 1 | haiku | low | A sibling section shows exactly how. |
| 2 | sonnet | medium | New logic; the worker decides the structure. |
| 3 | sonnet | low | Small, follows the existing account routes. |
| 4 | opus | high | Access control: the worker must find out whether another customer's data can leak. |

## Orchestrator instructions

### Order and parallel groups
Tasks 1 and 2 run in parallel (disjoint files); Task 3 after 2; Task 4 last, alone. Stop at each checkpoint, run its checks, tell the user briefly.

### Shared contract
`App\Services\InvoiceCsvExporter::download(User $user, int $year): StreamedResponse`. Route name `account.invoices.export`. Translation keys `account.export_invoices` and `account.csv.*`.

### Worker rules
Read `CLAUDE.md` first. Each worker edits only the files of its task, never commits and never runs migrations. Start every worker with the model of the table and write its effort at the top of its spec. Tests (Task 4) may fix the root cause of a failure in the others' code and must say so.

### Review and report
After each `worker_done` read the diff against the contract and the acceptance criteria. A problem goes back to the same worker. Tick the task in `tasks/todo.md` when it passes. At the end, a summary in the terminal for the user: what was done in plain words, one line per task (model, outcome, evidence), files changed, what was not verified and what is left to the user.

## Risks and open questions

- Very large invoice histories: the export streams, but a limit per year may still be wanted.
