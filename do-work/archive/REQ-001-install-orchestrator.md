---
id: REQ-001
title: "install.sh orchestrator with platform detection"
status: completed
claimed_at: 2026-03-27T00:00:00Z
completed_at: 2026-03-27T00:00:00Z
route: C
created_at: 2026-03-27T00:00:00Z
user_request: UR-001
related: [REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
batch: ivn-term-bootstrap
---

# install.sh orchestrator with platform detection

## What

Create the main `install.sh` entry point that detects the platform and orchestrates the full install flow by calling each sub-script in sequence.

## Detailed Requirements

### Supported Platforms

| Platform | Role | Notes |
|----------|------|-------|
| Arch-based Linux | Primary | Native packages via pacman |
| Debian/Ubuntu-based Linux | Primary | Native packages via apt |
| Red Hat/Fedora-based Linux | Primary | Native packages via dnf |
| macOS | Secondary | Shell/config setup. No full provisioning. Useful for UTM VMs and daily laptop. |

Primary use case: fresh Linux instances — physical boxes, VMs (OrbStack, UTM), VPS.

### The 11-step orchestration sequence:

1. **Detect platform** — Linux distro (via `/etc/os-release`) or macOS. Set flags for what to run.
2. **Run native script** (Linux only) — `install/native/{arch,debian,fedora}.sh`. Skip on macOS.
3. **Install Homebrew** — if not already present. Works on both Linux and macOS.
4. **Run `install/brew.sh`** — one package list, identical on every platform. macOS also gets cask packages.
5. **Install mise** — if not already present.
6. **Run `install/mise.sh`** — runtimes + AI/coding tools. Identical everywhere.
7. **Install Nerd Font** — `install/font.sh`. macOS: brew cask. Linux: download zip + fc-cache.
8. **Deploy configs** — copy `config/` into `~/.config/`. Set up `.bashrc` / `.zshrc`.
9. **Deploy bin scripts** — copy `bin/` to `~/.local/bin/`, make executable.
10. **Shell choice** — ask which shell to set as default login shell (bash or zsh). Both configured regardless.
11. **Interactive setup** (optional, via gum prompts) — git identity, GitHub CLI auth, Tailscale connection.

### macOS differences

- Step 2 is skipped (no native packages — brew handles everything)
- Step 7 uses `brew install --cask` instead of manual download
- Docker assumed installed separately (Docker Desktop)

### Platform detection logic

- Linux: read `/etc/os-release` to identify arch/debian/fedora family
- macOS: detect via `uname -s`
- Set distro flag used by subsequent scripts

### Per-project overrides

The bootstrap sets global defaults. Per-project overrides are handled by mise via `.mise.toml` in any project directory. No changes to the bootstrap needed — mise handles this natively.

### Architectural decisions

- Single repo structure: installer + dotfiles in one repo. One place to maintain.
- Three-tier split: native (OS-level), brew (standalone binaries), mise (runtimes + runtime-dependent tools).

## Constraints

- Must be idempotent — safe to re-run
- Each step should check if its tool is already installed before installing
- Use `gum` for interactive prompts (installed in step 4 via brew)
- Script should work when curl-piped (`curl | bash`) or run locally after clone

## Dependencies

- All other REQs produce scripts/configs that this orchestrator calls
- The orchestrator itself has no file dependencies beyond detecting the OS

## Builder Guidance

**Certainty: Firm** — the install flow is fully specified in the strategy doc. Follow the 11 steps exactly. The orchestrator calls sub-scripts; it does not contain package lists itself.

**Source repos**: Reference `omacom-io/omaterm` `install.sh` for structure and flow. Omaterm's installer handles Arch Linux only; ivn-term extends to Debian/Fedora and uses the three-tier (native/brew/mise) split instead of omaterm's approach. The overall orchestration pattern (detect → install → configure → setup) is similar.

## Full Context

See user-requests/UR-001/input.md and plans/package-strategy.md

## Verification

- **Source reference**: plans/package-strategy.md
- **Pre-fix coverage**: 85% (22/26 items covered)
- **Post-fix coverage**: 100% (26/26 items covered)

| # | Item | Status |
|---|------|--------|
| 1 | Arch-based Linux platform (Primary, pacman) | Full |
| 2 | Debian/Ubuntu-based Linux platform (Primary, apt) | Full |
| 3 | Red Hat/Fedora-based Linux platform (Primary, dnf) | Full |
| 4 | macOS platform (Secondary, shell/config only) | Full |
| 5 | install.sh as entry point | Full |
| 6 | Step 1: Detect platform via /etc/os-release or macOS | Full |
| 7 | Step 2: Run native script (Linux only) | Full |
| 8 | Step 3: Install Homebrew if not present | Full |
| 9 | Step 4: Run install/brew.sh, macOS gets casks | Full |
| 10 | Step 5: Install mise if not present | Full |
| 11 | Step 6: Run install/mise.sh | Full |
| 12 | Step 7: Install Nerd Font (platform-aware) | Full |
| 13 | Step 8: Deploy configs to ~/.config/, .bashrc/.zshrc | Full |
| 14 | Step 9: Deploy bin scripts to ~/.local/bin/ | Full |
| 15 | Step 10: Shell choice (bash or zsh default) | Full |
| 16 | Step 11: Interactive setup (git identity, gh auth, tailscale) | Full |
| 17 | macOS: step 2 skipped | Full |
| 18 | macOS: step 7 uses brew cask | Full |
| 19 | macOS: Docker Desktop assumed separate | Full |
| 20 | Idempotent / safe to re-run | Full |
| 21 | curl-pipe and local clone support | Full |
| 22 | gum for interactive prompts | Full |
| 23 | Per-project overrides via mise/.mise.toml | Full (added) |
| 24 | Single repo structure decision | Full (added) |
| 25 | Three-tier split decision | Full (added) |
| 26 | Primary use case: fresh Linux instances | Full (added) |

## Triage
**Route: C** — Complex
**Reasoning:** Main orchestrator script with 11-step sequence, multi-platform detection (4 OS families), conditional logic for macOS differences, idempotency requirements, and curl-pipe support. This is the central entry point that ties all other REQs together.

## Plan

### File: `install.sh` (~250-300 lines)

Single file at repo root. No other files created by this REQ.

### Structure (top to bottom)

1. **Shebang + strict mode** — `#!/usr/bin/env bash`, `set -euo pipefail`
2. **Output helpers** — `info()`, `success()`, `warn()`, `error()`, `step()` using raw ANSI escapes (tput may not exist on bare systems). Write to stderr.
3. **`command_exists()`** — `command -v "$1" &>/dev/null`
4. **`detect_platform()`** — Sets exported `PLATFORM` (linux/macos) and `DISTRO` (arch/debian/fedora/macos). Linux: parse `/etc/os-release` using `ID` and `ID_LIKE`. macOS: `uname -s == Darwin`.
5. **`resolve_repo_dir()`** — Sets exported `IVN_TERM_DIR`. Three cases: env override → `BASH_SOURCE` resolves to real repo → curl-pipe (clone to `~/.ivn-term`).
6. **`ensure_git()`** — On bare systems, install git directly via system pkg manager before anything else.
7. **Root check** — Refuse to run as root ($EUID == 0) since Homebrew rejects root.
8. **Step functions** — `step_01` through `step_11`, one per orchestration step.
9. **`main()`** — Calls resolve_repo_dir, detect_platform, then all 11 steps in sequence.

### Step function details

| Step | Function | Guard/Logic |
|------|----------|-------------|
| 1 | `step_01_detect_platform` | Calls detect_platform(), prints result |
| 2 | `step_02_native_packages` | Skip on macOS. Runs `install/native/${DISTRO}.sh` |
| 3 | `step_03_install_homebrew` | `command_exists brew && return`. Official installer. Evals brew shellenv for current session. |
| 4 | `step_04_brew_packages` | Runs `install/brew.sh`. Passes `$PLATFORM` for cask logic. |
| 5 | `step_05_install_mise` | `command_exists mise && return`. `curl https://mise.run \| sh`. Evals mise activate. |
| 6 | `step_06_mise_runtimes` | Runs `install/mise.sh` |
| 7 | `step_07_nerd_font` | Runs `install/font.sh`. Passes `$PLATFORM`. |
| 8 | `step_08_deploy_configs` | `rsync -a config/ ~/.config/`. Deploy .bashrc/.zshrc with backup of existing. |
| 9 | `step_09_deploy_bin` | Copy bin/ to ~/.local/bin/, chmod +x |
| 10 | `step_10_shell_choice` | gum choose bash/zsh, chsh. Check /etc/shells. Fallback to read -p if no gum. |
| 11 | `step_11_interactive_setup` | Optional. Ask first, then delegate to ivn-term-setup. |

### Idempotency patterns
- **Guard clause** — steps 3, 5 (command_exists)
- **Delegation** — steps 2, 4, 6, 7 (sub-scripts handle it)
- **Overwrite-is-correct** — steps 8, 9 (configs/bin always deployed fresh)

### Edge cases
- No git on bare system → `ensure_git()` installs it directly
- Homebrew/mise PATH not in current session → explicit eval after install
- chsh requires shell in /etc/shells → check and add if needed
- curl-pipe: clone to ~/.ivn-term, pull if already exists

### Sub-script context
Exports `IVN_TERM_DIR`, `PLATFORM`, `DISTRO` for sub-scripts.

*Generated by Plan agent*

## Plan Verification

**Source:** REQ-001 requirements + plans/package-strategy.md install flow
**Target:** Plan above

| # | Requirement | Plan coverage | Status |
|---|-------------|--------------|--------|
| 1 | Platform detection (4 OS families) | detect_platform() with ID/ID_LIKE parsing | Full |
| 2 | 11-step sequence | step_01 through step_11 | Full |
| 3 | macOS: skip step 2 | Guard in step_02 | Full |
| 4 | macOS: brew cask for font | Passes $PLATFORM to font.sh | Full |
| 5 | Idempotent / safe to re-run | Three patterns documented | Full |
| 6 | curl-pipe support | resolve_repo_dir() with clone fallback | Full |
| 7 | Local clone support | BASH_SOURCE resolution | Full |
| 8 | gum for interactive prompts | Steps 10, 11 use gum with fallback | Full |
| 9 | Sub-scripts called, no package lists in orchestrator | All steps delegate to install/*.sh | Full |
| 10 | Exported context for sub-scripts | IVN_TERM_DIR, PLATFORM, DISTRO | Full |
| 11 | Bare system bootstrap (no git) | ensure_git() | Full |
| 12 | Not run as root | Root check at top | Full |
| 13 | Deploy configs to ~/.config/ | step_08 with rsync | Full |
| 14 | Deploy .bashrc/.zshrc with backup | step_08 backup logic | Full |
| 15 | Deploy bin scripts | step_09 copy + chmod | Full |
| 16 | Shell choice | step_10 gum choose + chsh | Full |
| 17 | Interactive setup optional | step_11 asks first | Full |

**Coverage: 100%** (17/17 requirements mapped to plan steps)

## Exploration
Not needed — plan is fully specified.

## Testing
**Tests run:** shellcheck (not available), manual review
**Result:** No test infrastructure (shell bootstrap project). Script structure verified via read.
**New tests:** N/A — shell bootstrap, manual testing on target platforms required.
*Verified by work action*

## Implementation Summary
- Created `install.sh` (425 lines) — main orchestrator with all 11 steps
- Platform detection via `/etc/os-release` (ID + ID_LIKE) and `uname -s`
- Repo resolver handles env override, local clone, and curl-pipe (clone to `~/.ivn-term`)
- `ensure_git()` bootstraps git on bare systems before clone
- Root check rejects EUID 0
- All steps delegate to sub-scripts (which don't exist yet — later REQs)
- Missing sub-scripts get a warn + skip (graceful degradation)
- Config deploy uses rsync, .bashrc/.zshrc backup with marker detection
- Shell choice with gum (fallback to read), chsh + /etc/shells handling
- Interactive setup is optional with gum confirm
