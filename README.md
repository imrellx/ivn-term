# ivn-term

Personal terminal bootstrap -- one script to provision a complete terminal environment on a fresh Linux box or macOS.

Inspired by DHH's [omaterm](https://github.com/omacom-io/omaterm) / [omadots](https://github.com/omacom-io/omadots). Rebuilt around a four-tier package strategy: native, Homebrew, mise, and config-only.

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USER/ivn-term/main/install.sh | bash
```

Or clone and run locally:

```bash
git clone https://github.com/YOUR_USER/ivn-term.git
cd ivn-term
./install.sh
```

---

## What You Get

### Native (system-level, Linux only)

| Package | Purpose |
|---------|---------|
| build-essential / base-devel | Compiler toolchain |
| git | Version control |
| docker (+buildx, compose) | Containers |
| openssh-server | SSH daemon |
| curl, wget, gpg | Bootstrap deps |
| less, man-db | Core pager + man pages |
| sudo, inetutils, whois | System utilities |
| libssl-dev, libyaml | Build dependencies |

### Brew (standalone CLIs, all platforms)

| Category | Packages |
|----------|----------|
| Editors | neovim, vim, helix |
| Shell & terminal | zsh, starship, fzf, eza, zoxide, tmux, sesh |
| File managers | yazi, superfile |
| Dev tools | lazygit, lazydocker, gh, luarocks, clang, llvm |
| Python companion | uv, ruff, ty |
| Monitoring & utils | btop, jq, gum, tldr |
| Network | tailscale |

### mise (runtimes + AI tools)

| Runtimes | AI / coding tools |
|----------|-------------------|
| node (22+), bun | claude-code |
| python | codex-cli |
| rust (via rustup) | gemini-cli |
| go | opencode |
| zig | pi |
| ruby | oh-my-pi |
| swift | |

### Config-only

| Tool | Notes |
|------|-------|
| ghostty | Flexoki-dark ANSI palette. Config ships in repo, binary installed manually. |

---

## Supported Platforms

| Platform | Role | Package manager |
|----------|------|-----------------|
| Arch-based Linux | Primary | pacman |
| Debian/Ubuntu-based Linux | Primary | apt |
| Red Hat/Fedora-based Linux | Primary | dnf |
| macOS | Secondary | brew (no native step) |

Primary use case: fresh Linux instances -- physical boxes, VMs (OrbStack, UTM), VPS. macOS is supported for daily laptop and UTM VMs but skips native provisioning.

---

## What Happens

The installer runs 11 steps in sequence:

1. Detect platform (Linux distro or macOS)
2. Install native packages (Linux only)
3. Install Homebrew
4. Install brew packages (one list, all platforms)
5. Install mise
6. Install runtimes + AI tools via mise
7. Install BlexMono Nerd Font
8. Deploy configs to `~/.config/`
9. Deploy bin scripts to `~/.local/bin/`
10. Choose default shell (bash or zsh)
11. Optional interactive setup (git identity, gh auth, tailscale)

See `docs/architecture.md` for the full breakdown.

---

## Post-Install

Four utility scripts are installed to `~/.local/bin/`:

| Command | Purpose |
|---------|---------|
| `ivn-term-setup` | First-boot wizard: git identity, GitHub CLI auth, Tailscale |
| `ivn-term-refresh` | Re-run the installer to pick up changes |
| `ivn-term-ssh` | SSH key-based auth setup, optionally disable password auth |
| `ivn-term-theme` | Switch Neovim colorscheme for experimentation |

---

## Theming

Flexoki-dark everywhere. Most tools (tmux, starship, btop, lazygit) use ANSI named colors and inherit their palette from the terminal emulator. Flexoki-dark is defined once in the ghostty config. Change your terminal theme, everything follows. Only neovim has its own colorscheme (with transparency so the terminal background bleeds through).

Details in `docs/architecture.md`.

---

## Per-Project Overrides

Drop a `.mise.toml` in any project directory to pin different runtime versions -- mise handles this natively, no changes to the bootstrap needed.

---

## Links

- `docs/architecture.md` -- full install flow, config structure, theming details
- `docs/operations.md` -- day-to-day usage, refresh, troubleshooting
