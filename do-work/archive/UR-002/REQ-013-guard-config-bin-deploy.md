---
id: REQ-013
title: "Guard config and bin deployment in install.sh steps 8-9"
status: completed
claimed_at: 2026-03-27T00:04:00Z
completed_at: 2026-03-27T00:05:00Z
route: A
created_at: 2026-03-27T00:00:00Z
user_request: UR-002
related: [REQ-009]
---

# Guard config and bin deployment in install.sh steps 8-9

## What

Wrap rsync (step 8) and cp (step 9) in `install.sh` with `if !` blocks and actionable error messages.

## Detailed Requirements

- Wrap `rsync` call in step 8 (`step_08_deploy_configs`) with `if !` that prints: `"Failed to deploy configs — check permissions on ~/.config/"`
- Wrap `cp` in the step 9 loop (`step_09_deploy_bin`) with `if !` that names the specific script that failed
- Minimal additions — two `if !` blocks total

## Builder Guidance

**Certainty:** Firm — plan specifies exact messages and scope.
**File:** `install.sh` (inside `step_08_deploy_configs` and `step_09_deploy_bin`)

## Verification

**Source**: UR-002/input.md (Change 5)
**Pre-fix coverage**: 100% (3/3 items)
**Post-fix coverage**: 100% (3/3 items)

### Coverage Map

| # | Item | Target Location | Status |
|---|------|-----------------|--------|
| 1 | Wrap rsync in step 8 with permissions message | Detailed Requirements | Full |
| 2 | Wrap cp in step 9 loop naming specific script | Detailed Requirements | Full |
| 3 | Minimal — two if ! blocks total | Detailed Requirements | Full |

*Verified by do action*

## Triage
**Route: A** — Simple
**Reasoning:** Two if ! blocks, exact messages specified, single file.

## Implementation Summary
- Wrapped rsync in step 8 with if ! and permissions error message
- Wrapped cp in step 9 loop with if ! naming the specific script that failed (continues to next script)
- File changed: install.sh
