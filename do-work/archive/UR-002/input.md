---
id: UR-002
title: Improve error handling across install scripts
created_at: 2026-03-27T00:00:00Z
requests: [REQ-009, REQ-010, REQ-011, REQ-012, REQ-013]
word_count: 890
---

## Summary

Bring all install scripts up to the mise.sh standard of error handling. The plan covers 5 changes across install.sh, brew.sh, native scripts, font.sh, and config/bin deployment steps.

## Verbatim Input

# Plan: Improve error handling across install scripts

## Context

mise.sh already has solid error handling — per-item install with failure collection and a summary at the end. The rest of the scripts (install.sh, brew.sh, native scripts, font.sh) follow a "happy path or die" pattern: `set -euo pipefail` kills the script on any failure with no wrapper context. You see the raw tool error but no indication of *which step* failed or *what to do about it*.

Goal: bring all scripts up to the mise.sh standard without over-engineering.

## Design decision: fail-fast vs. continue

Steps 1-7 have real dependencies (can't run brew packages without brew, can't run mise runtimes without mise). Steps 8-11 are independent — they deploy configs, bin scripts, set shell, and run setup.

**Approach:** Sub-scripts that install multiple independent items (brew.sh, mise.sh, font.sh) handle partial failure internally — they collect failures, print a summary, and **exit 0** so install.sh continues. install.sh itself stays fail-fast via `set -e` + trap — if a *step-level* failure occurs (brew not installed at all, native packages completely broken), that's a real blocker and the installer should stop with clear context.

This matches what mise.sh already does and keeps the install.sh control flow simple.

## Changes

### 1. `install.sh` — Add a trap for step-level failure reporting

The single biggest win. Add a `trap` on `ERR` that prints which step was running when things blew up.

- Track the current step name in a variable (e.g., `CURRENT_STEP`)
- Set it at the top of each `step_XX_*` function
- Trap prints: `[error] Failed during: Step 4/11 — Brew packages`
- Actionable hint per step type:
  - Steps with standalone scripts (2, 4, 6, 7): `"You can re-run this step with: bash $IVN_TERM_DIR/install/<script>.sh"`
  - Inline steps (3, 5, 8-11) and pre-flight: `"Re-run the full installer — completed steps will be skipped."`
- Store the re-run hint alongside `CURRENT_STEP` (e.g., a second variable `CURRENT_HINT`)
- This wraps ALL sub-script failures automatically — no changes needed in the step functions themselves

**Pre-flight coverage:** Set `CURRENT_STEP` before `check_not_root`, `ensure_git`, and `resolve_repo_dir` as well (e.g., `CURRENT_STEP="Pre-flight — resolving repo directory"`), so bootstrap failures also get wrapped context.

**File:** `install.sh`

### 2. `install/brew.sh` — Per-package install with failure collection

Match the mise.sh pattern:
- Loop over `PACKAGES` array
- Try each `brew install` individually
- Collect failures into a `failed_packages` array
- Print summary at the end with retry instruction (`brew install <pkg>`)
- **Exit 0 even on partial failure** — partial success is not a blocker for config deployment and later steps. Only exit 1 if brew itself isn't available (the existing guard on line 7-9).
- Remove `set -e` for the install loop (use `if !` pattern — note: `if` naturally suppresses `set -e` in bash, so the surrounding `set -euo pipefail` stays in place for everything else)

**Speed trade-off:** Per-package `brew install` is slower than a single batch call because each invocation has brew startup overhead. This is an acceptable trade-off for a one-time installer that runs on a fresh box. The resilience gain (knowing exactly which package failed, installing the rest) outweighs the speed cost here.

**File:** `install/brew.sh`

### 3. `install/native/{arch,debian,fedora}.sh` — Wrap install and post-install with clear error messages

Native packages are system-level — if `apt-get` can't install `git`, you have a broken system. Per-package looping adds complexity for minimal benefit here. Instead:
- Wrap the main install command in an `if !` block
- On failure, print the exact command that failed so the user can re-run it manually with `sudo`
- **Exit 1 on main package failure** — native packages are build dependencies for everything downstream
- Wrap Docker post-install steps (systemctl, usermod) in `if !` blocks with specific guidance (e.g., `"Failed to add $USER to docker group — run: sudo usermod -aG docker $USER"`)
- Docker post-install failures are **non-fatal warnings** — they shouldn't block the rest of the installer

**Fedora Docker repo:** `fedora.sh` has a multi-step Docker repo addition (dnf-plugins-core → detect DNF5 syntax → add repo → install Docker CE). Wrap the repo addition in its own `if !` block with guidance: `"Failed to add Docker CE repo — see https://docs.docker.com/engine/install/fedora/"`. If repo addition fails, skip Docker package install (no point trying).

**Files:** `install/native/arch.sh`, `install/native/debian.sh`, `install/native/fedora.sh`

### 4. `install/font.sh` — Add error messages around key operations

- Wrap `curl` download in an `if !` with a message about the URL being unreachable
- Wrap `unzip` in an `if !` with a message about the zip being corrupt or incomplete
- Wrap `fc-cache` failure as non-fatal — print a warning (font is installed, cache rebuilds on next login)
- **Exit 0 on failure** — a missing Nerd Font is cosmetic, not a blocker

**File:** `install/font.sh`

### 5. `install.sh` steps 8-9 — Guard config and bin deployment

Steps 8 (deploy configs) and 9 (deploy bin scripts) use `rsync` and `cp`/`chmod`. These are low-risk but could fail on permissions or disk issues.

- Wrap the `rsync` call in step 8 with an `if !` that prints: `"Failed to deploy configs — check permissions on ~/.config/"`
- Wrap the `cp` in the step 9 loop with an `if !` that names the specific script that failed

Minimal additions — two `if !` blocks total.

**File:** `install.sh` (inside `step_08_deploy_configs` and `step_09_deploy_bin`)

## What we're NOT doing

- No retry logic — complexity for marginal gain
- No per-package looping for native packages — they succeed or fail as a group
- No log files — terminal output is sufficient for an interactive installer
- No changes to mise.sh — it's already the model

## Verification

1. Read through each modified script to confirm patterns are consistent
2. Test happy path: re-run `./install.sh` on a provisioned system — should complete cleanly with no spurious warnings
3. Test failure path: temporarily add a bogus package name to brew and native lists, confirm you get:
   - Clear step-level context from install.sh trap (including the actionable hint)
   - Per-package failure summary from brew.sh
   - Actionable error message from native scripts
4. Test pre-flight failure: point `git clone` at a bad URL, confirm the trap fires with "Pre-flight" context
5. Test partial-failure continuation: add a bogus brew package, confirm brew.sh prints a summary AND install.sh continues to steps 8-11
6. Remove bogus changes and confirm clean run again
