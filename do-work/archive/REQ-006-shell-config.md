---
id: REQ-006
title: "Shell configuration (bash + zsh shared layer)"
status: completed
claimed_at: 2026-03-27T00:00:00Z
completed_at: 2026-03-27T00:00:00Z
route: B
created_at: 2026-03-27T00:00:00Z
user_request: UR-001
batch: ivn-term-bootstrap
---

# Shell configuration (bash + zsh shared layer)

## What

Pull the shell config architecture from omadots (`omacom-io/omadots` — `config/shell/` directory) and adapt for ivn-term. The omadots shell layer is already structured as a shared config sourced by both bash and zsh.

## Detailed Requirements

### Files to create

```
config/shell/
  aliases        # Shared — sourced by both bash and zsh
  envs           # Shared — sourced by both
  functions      # Shared — sourced by both
  inits          # Shared — sourced by both (eval statements for starship, zoxide, fzf, etc.)
  inputrc        # Bash-specific (readline)
  zoptions       # Zsh-specific (setopt)
.bashrc          # Sources config/shell/all
.zshrc           # Sources config/shell/all
```

### Shell config architecture

- Bash + zsh with a shared config layer. No fish — POSIX-incompatible syntax means double maintenance for no real gain.
- Both shells installed and configured regardless of which is chosen as default
- Bash is always there (Linux default), zsh installed via brew for consistency
- Bootstrap asks which shell to set as default login shell (handled by install.sh)

### config/shell/aliases
- Aliases for eza (ls replacement), bat, etc.
- Common git aliases
- Navigation shortcuts

### config/shell/envs
- PATH additions (~/.local/bin, brew paths, mise paths)
- EDITOR, VISUAL settings
- XDG directories

### config/shell/functions
- Utility shell functions

### config/shell/inits
- `eval "$(starship init bash)"` / `eval "$(starship init zsh)"`
- `eval "$(zoxide init bash)"` / `eval "$(zoxide init zsh)"`
- fzf initialization
- mise activation (`eval "$(mise activate bash)"` / `eval "$(mise activate zsh)"`)
- mise activation

### config/shell/inputrc
- Bash readline settings

### config/shell/zoptions
- Zsh setopt settings

### .bashrc and .zshrc
- Source all shared config files from config/shell/
- Source shell-specific files
- Keep minimal — just sourcing

## Constraints

- Shared files must use POSIX-compatible syntax (no bash-isms or zsh-isms)
- Shell-specific init commands (starship, zoxide) need conditional logic or separate eval per shell
- inits file needs to detect which shell is running for correct eval commands

## Builder Guidance

**Certainty: Firm** — pull from omadots repo (`omacom-io/omadots`, `config/shell/` directory). The shell configs there already have aliases (eza, fzf, zoxide, git, docker, nvim, tmux, claude), functions (tmux layouts, git worktree helpers, port forwarding, media conversion), envs (EDITOR, PATH), and inits (mise, starship, zoxide, fzf). Adapt naming references from `omaterm` to `ivn-term`. The `.bashrc` in omaterm is a two-liner: sources `~/.config/shell/all` + auto-attaches tmux.

**Source repo**: `omacom-io/omadots` — `config/shell/` and root `.bashrc`/`.bash_profile`/`.zshrc`/`.zprofile`

## Full Context

See plans/package-strategy.md § "Shell Config Architecture"

## Verification

- **Source reference**: plans/package-strategy.md § "Shell Config Architecture", "Shell & Terminal"
- **Pre-fix coverage**: 87% (13/15 items covered)
- **Post-fix coverage**: 100% (15/15 items covered)

| # | Item | Status |
|---|------|--------|
| 1 | config/shell/aliases (shared) | Full |
| 2 | config/shell/envs (shared) | Full |
| 3 | config/shell/functions (shared) | Full |
| 4 | config/shell/inits (shared evals) | Full |
| 5 | config/shell/inputrc (bash readline) | Full |
| 6 | config/shell/zoptions (zsh setopt) | Full |
| 7 | .bashrc sources config/shell/all | Full |
| 8 | .zshrc sources config/shell/all | Full |
| 9 | Bash + zsh, no fish decision | Full (fixed: added no-fish reasoning) |
| 10 | Both shells configured regardless of default | Full |
| 11 | Bash always there, zsh via brew | Full |
| 12 | Bootstrap asks which shell as default | Full |
| 13 | starship init eval | Full |
| 14 | zoxide init eval | Full |
| 15 | mise activation eval | Full (added) |
