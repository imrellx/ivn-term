---
id: REQ-003
title: "Homebrew install script"
status: completed
claimed_at: 2026-03-27T00:00:00Z
completed_at: 2026-03-27T00:00:00Z
route: B
created_at: 2026-03-27T00:00:00Z
user_request: UR-001
batch: ivn-term-bootstrap
---

# Homebrew install script

## What

Create `install/brew.sh` that installs all Homebrew packages — one list, identical on every platform. macOS also gets cask packages.

## Detailed Requirements

### Shell & Terminal
- zsh — user's primary shell (install via brew on Linux; macOS has it by default)
- starship — prompt
- fzf — fuzzy finder
- eza — modern ls
- zoxide — smart cd
- tmux — terminal multiplexer
- sesh — tmux session manager (depends on tmux + zoxide, uses fzf/gum for picker)

### File Managers
- yazi — TUI file manager (Rust)
- superfile (spf) — multi-pane TUI file manager (Go), needs Nerd Font

### Editors
- neovim — primary editor
- vim
- helix

### System Monitoring & Utilities
- btop — system monitor
- jq — JSON processor
- gum — interactive CLI prompts
- tldr — simplified man pages

### Development Tools
- lazygit — Git TUI
- lazydocker — Docker TUI
- gh — GitHub CLI
- luarocks — Lua package manager (neovim plugins)
- clang — C/C++ compiler
- llvm — compiler infrastructure

### Language Companion Tools (standalone binaries)
- uv — Python package manager (Rust binary)
- ruff — Python linter/formatter (Rust binary)
- ty — Python type checker (Rust binary)
- zig — Zig compiler

### Network
- tailscale — VPN/mesh networking

### macOS-only casks
- font-blex-mono-nerd-font — IBM Plex Mono Nerd Font (macOS only; Linux uses manual install)

## Constraints

- One package list for all platforms (except casks)
- Use `brew install` for formulae, `brew install --cask` for casks
- Check if brew is installed before running (error if not)
- Idempotent — brew handles already-installed packages gracefully

## Builder Guidance

**Certainty: Firm** — full package list is specified. Use a simple array + loop pattern. Detect macOS for cask installs.

## Full Context

See plans/package-strategy.md § "Homebrew"

## Verification

- **Source reference**: plans/package-strategy.md § "Homebrew", "Homebrew (macOS-only casks)", "Language Companion Tools"
- **Pre-fix coverage**: 100% (28/28 items covered)
- **Post-fix coverage**: 100% (28/28 items covered)

| # | Item | Status |
|---|------|--------|
| 1 | zsh (brew on Linux, macOS default) | Full |
| 2 | starship | Full |
| 3 | fzf | Full |
| 4 | eza | Full |
| 5 | zoxide | Full |
| 6 | tmux | Full |
| 7 | sesh (depends on tmux + zoxide, uses fzf/gum) | Full |
| 8 | yazi (optional deps noted) | Full |
| 9 | superfile (spf, needs Nerd Font) | Full |
| 10 | neovim | Full |
| 11 | vim | Full |
| 12 | helix | Full |
| 13 | btop | Full |
| 14 | jq | Full |
| 15 | gum | Full |
| 16 | tldr | Full |
| 17 | lazygit | Full |
| 18 | lazydocker | Full |
| 19 | gh | Full |
| 20 | luarocks | Full |
| 21 | clang | Full |
| 22 | llvm | Full |
| 23 | uv (Python, Rust binary) | Full |
| 24 | ruff (Python, Rust binary) | Full |
| 25 | ty (Python, Rust binary) | Full |
| 26 | zig | Full |
| 27 | tailscale | Full |
| 28 | font-blex-mono-nerd-font (macOS cask only) | Full |
