---
id: REQ-012
title: "Add error messages around key operations in font.sh"
status: completed
claimed_at: 2026-03-27T00:03:00Z
completed_at: 2026-03-27T00:04:00Z
route: A
created_at: 2026-03-27T00:00:00Z
user_request: UR-002
---

# Add error messages around key operations in font.sh

## What

Wrap curl, unzip, and fc-cache in `install/font.sh` with `if !` blocks and actionable error messages.

## Detailed Requirements

- Wrap `curl` download in `if !` with message about URL being unreachable
- Wrap `unzip` in `if !` with message about zip being corrupt or incomplete
- Wrap `fc-cache` failure as **non-fatal** — print warning (font is installed, cache rebuilds on next login)
- **Exit 0 on failure** — a missing Nerd Font is cosmetic, not a blocker

## Builder Guidance

**Certainty:** Firm — plan specifies exact operations to wrap and exit behavior.
**File:** `install/font.sh`

## Verification

**Source**: UR-002/input.md (Change 4)
**Pre-fix coverage**: 100% (4/4 items)
**Post-fix coverage**: 100% (4/4 items)

### Coverage Map

| # | Item | Target Location | Status |
|---|------|-----------------|--------|
| 1 | Wrap curl with unreachable message | Detailed Requirements | Full |
| 2 | Wrap unzip with corrupt/incomplete message | Detailed Requirements | Full |
| 3 | fc-cache non-fatal warning | Detailed Requirements | Full |
| 4 | Exit 0 on failure (cosmetic, not blocker) | Detailed Requirements | Full |

*Verified by do action*

## Triage
**Route: A** — Simple
**Reasoning:** Three if ! wraps in a single file, exact messages specified.

## Implementation Summary
- Wrapped curl with unreachable URL warning + exit 0
- Wrapped unzip with corrupt/incomplete warning + exit 0
- Wrapped fc-cache as non-fatal warning (font installed, cache rebuilds on login)
- File changed: install/font.sh
