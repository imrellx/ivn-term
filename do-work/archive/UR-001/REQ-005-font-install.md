---
id: REQ-005
title: "Nerd Font install script"
status: completed
claimed_at: 2026-03-27T00:00:00Z
completed_at: 2026-03-27T00:00:00Z
route: A
created_at: 2026-03-27T00:00:00Z
user_request: UR-001
batch: ivn-term-bootstrap
---

# Nerd Font install script

## What

Create `install/font.sh` that installs BlexMono Nerd Font (IBM Plex Mono) with platform-aware logic.

## Detailed Requirements

### macOS
- `brew install --cask font-blex-mono-nerd-font`

### Linux
- Download zip from Nerd Fonts GitHub releases
- Extract to `~/.local/share/fonts/`
- Run `fc-cache -fv`

Three lines in the install script. Brew casks are unreliable for fonts on Linux, hence the manual approach.

### Font is required by
- superfile (icons)
- yazi (icons)
- starship (glyphs)

## Constraints

- Platform detection (macOS vs Linux)
- Idempotent — check if font is already installed before downloading
- Use latest Nerd Fonts release

## Builder Guidance

**Certainty: Firm** — two clear paths, well-specified.

## Full Context

See plans/package-strategy.md § "Manual Install (Linux only)" and "Homebrew (macOS-only casks)"

## Verification

- **Source reference**: plans/package-strategy.md § "Manual Install (Linux only)", "Homebrew (macOS-only casks)"
- **Pre-fix coverage**: 100% (8/8 items covered)
- **Post-fix coverage**: 100% (8/8 items covered)

| # | Item | Status |
|---|------|--------|
| 1 | BlexMono Nerd Font (IBM Plex Mono) | Full |
| 2 | macOS: brew install --cask font-blex-mono-nerd-font | Full |
| 3 | Linux: download zip from Nerd Fonts GitHub releases | Full |
| 4 | Linux: extract to ~/.local/share/fonts/ | Full |
| 5 | Linux: run fc-cache -fv | Full |
| 6 | Required by superfile (icons) | Full |
| 7 | Required by yazi (icons) | Full |
| 8 | Required by starship (glyphs) | Full |
