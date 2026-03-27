---
id: REQ-008
title: "Bin utility scripts (refresh, setup, ssh, theme)"
status: completed
claimed_at: 2026-03-27T00:00:00Z
completed_at: 2026-03-27T00:00:00Z
route: B
created_at: 2026-03-27T00:00:00Z
user_request: UR-001
batch: ivn-term-bootstrap
---

# Bin utility scripts (refresh, setup, ssh, theme)

## What

Create four utility scripts in `bin/` that get installed to `~/.local/bin/`. All use `gum` for interactive prompts.

## Detailed Requirements

### bin/ivn-term-refresh
- Re-run the installer to pick up new packages or overwrite configs
- Prompts for confirmation before proceeding
- Essentially re-invokes install.sh

### bin/ivn-term-setup
- First-boot wizard. Runs once (uses a marker file to track).
- Prompts for:
  - Git identity (name, email)
  - GitHub CLI auth (`gh auth login`)
  - Tailscale connection

### bin/ivn-term-ssh
- Add SSH public key for remote access
- Optionally disables password auth
- Restarts sshd after changes

### bin/ivn-term-theme
- Switch Neovim colorscheme (and potentially other tools)
- Saves selection to `~/.config/ivn-term/nvim.theme`
- Default: flexoki-dark

### Common patterns
- All scripts adapted from DHH's omaterm bin scripts
- Renamed with `ivn-term-` prefix
- All use `gum` for interactive prompts (gum installed via brew)
- Installed to `~/.local/bin/` and made executable

## Constraints

- Must be executable (`chmod +x`)
- `gum` dependency — should check if gum is available
- `ivn-term-setup` marker file prevents re-running accidentally
- `ivn-term-ssh` modifies sshd_config — needs sudo

## Builder Guidance

**Certainty: Firm** — pull directly from omaterm repo (`omacom-io/omaterm`, `bin/` directory). The scripts exist as `omaterm-refresh`, `omaterm-setup`, `omaterm-ssh`, `omaterm-theme`. Rename prefix from `omaterm-` to `ivn-term-`. Change config paths from `~/.config/omaterm/` to `~/.config/ivn-term/`. The theme script supports 16 themes via `gum choose` — update default from tokyonight to flexoki-dark.

**Source repo**: `omacom-io/omaterm` — `bin/` directory

## Full Context

See plans/package-strategy.md § "Bin Scripts"

## Verification

- **Source reference**: plans/package-strategy.md § "Bin Scripts"
- **Pre-fix coverage**: 100% (13/13 items covered)
- **Post-fix coverage**: 100% (13/13 items covered)

| # | Item | Status |
|---|------|--------|
| 1 | ivn-term-refresh (re-run installer, prompts confirmation) | Full |
| 2 | ivn-term-setup (first-boot wizard, marker file) | Full |
| 3 | ivn-term-setup: git identity prompt | Full |
| 4 | ivn-term-setup: gh auth login | Full |
| 5 | ivn-term-setup: Tailscale connection | Full |
| 6 | ivn-term-ssh (SSH key auth setup) | Full |
| 7 | ivn-term-ssh: optionally disable password auth | Full |
| 8 | ivn-term-ssh: restart sshd | Full |
| 9 | ivn-term-theme (switch neovim colorscheme) | Full |
| 10 | ivn-term-theme: saves to ~/.config/ivn-term/nvim.theme | Full |
| 11 | ivn-term-theme: default flexoki-dark | Full |
| 12 | All scripts use gum for interactive prompts | Full |
| 13 | Adapted from DHH's omaterm, renamed ivn-term- prefix | Full |
