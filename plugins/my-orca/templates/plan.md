# Plan: <title>

Status: awaiting approval
Request: <the user's request, one or two lines>

## Overview

<One paragraph: what is built and why.>

## Architecture Decisions

- <Decision and its reason.>

## Tasks

### Task 1: <short title>

**Description:** <One paragraph.>

**Acceptance criteria:**
- [ ] <Specific, testable condition.>

**Verification:**
- [ ] <Command or check that proves it.>

**Dependencies:** None

**Files:**
- `<path/to/file>`

**Estimated scope:** S

### Task 2: <short title>

**Description:** <...>

**Acceptance criteria:**
- [ ] <...>

**Verification:**
- [ ] <...>

**Dependencies:** 1

**Files:**
- `<path/to/file>`

**Estimated scope:** M

### Checkpoint after Tasks 1-2
- [ ] <Tests pass, build clean, the flow works.>

## Model and effort per task

| Task | Model | Effort | Why |
|---|---|---|---|
| 1 | haiku | low | <A sibling already shows how.> |
| 2 | sonnet | medium | <New logic, the worker decides the structure.> |

## Orchestrator instructions

### Order and parallel groups
<Which tasks first, which in parallel (disjoint files only), which wait, where the checkpoints are.>

### Shared contract
<Names and signatures that cross tasks.>

### Worker rules
<Project rules for every spec, what never to run, model and effort per worker, files per worker.>

### Review and report
<How each worker's output is reviewed, how problems go back, the final summary in the terminal for the user.>

## Risks and open questions

- <Risk or open question, or "None".>
