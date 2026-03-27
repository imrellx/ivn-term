---
id: REQ-011
title: "Wrap native script install/post-install with clear error messages"
status: completed
claimed_at: 2026-03-27T00:02:00Z
completed_at: 2026-03-27T00:03:00Z
route: B
created_at: 2026-03-27T00:00:00Z
user_request: UR-002
---

# Wrap native script install/post-install with clear error messages

## What

Add `if !` error wrapping to `install/native/{arch,debian,fedora}.sh` for the main install command and Docker post-install steps.

## Detailed Requirements

- Wrap main install command in `if !` block
- On failure, print the exact command that failed so user can re-run with `sudo`
- **Exit 1 on main package failure** — native packages are build dependencies for everything downstream
- Wrap Docker post-install steps (systemctl, usermod) in `if !` blocks with specific guidance (e.g., `"Failed to add $USER to docker group — run: sudo usermod -aG docker $USER"`)
- Docker post-install failures are **non-fatal warnings** — don't block the installer
- **Fedora-specific:** fedora.sh has multi-step Docker repo addition (dnf-plugins-core -> detect DNF5 syntax -> add repo -> install Docker CE). Wrap repo addition in its own `if !` block with guidance: `"Failed to add Docker CE repo — see https://docs.docker.com/engine/install/fedora/"`. If repo addition fails, skip Docker package install.
- No per-package looping — native packages succeed or fail as a group

## Builder Guidance

**Certainty:** Firm — plan specifies exact error messages and fatal/non-fatal behavior.
**Files:** `install/native/arch.sh`, `install/native/debian.sh`, `install/native/fedora.sh`

## Verification

**Source**: UR-002/input.md (Change 3)
**Pre-fix coverage**: 100% (7/7 items)
**Post-fix coverage**: 100% (7/7 items)

### Coverage Map

| # | Item | Target Location | Status |
|---|------|-----------------|--------|
| 1 | Wrap main install in if ! | Detailed Requirements | Full |
| 2 | Print exact failed command for manual re-run | Detailed Requirements | Full |
| 3 | Exit 1 on main package failure | Detailed Requirements | Full |
| 4 | Docker post-install in if ! with guidance | Detailed Requirements | Full |
| 5 | Docker failures are non-fatal warnings | Detailed Requirements | Full |
| 6 | Fedora Docker repo wrapping with skip logic | Detailed Requirements | Full |
| 7 | No per-package looping | Detailed Requirements | Full |

*Verified by do action*

## Triage
**Route: B** — Medium
**Reasoning:** Same pattern applied to 3 files, with Fedora-specific Docker repo wrapping adding complexity.

## Testing
**Tests run:** `bash -n` on all three scripts
**Result:** All syntax valid
**New tests:** None
*Verified by work action*

## Implementation Summary
- arch.sh: Wrapped pacman -Syy and pacman -S with if ! (exit 1), Docker post-install as non-fatal warnings
- debian.sh: Wrapped apt-get update and apt-get install with if ! (exit 1), Docker post-install as non-fatal warnings
- fedora.sh: Wrapped dnf dev tools and packages with if ! (exit 1), Docker repo addition with docker_repo_ok flag pattern (skip Docker CE if repo fails), Docker post-install as non-fatal warnings
- Files changed: install/native/{arch,debian,fedora}.sh
