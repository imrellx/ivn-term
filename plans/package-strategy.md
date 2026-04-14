# ivn-term — Package & Implementation Strategy

> Living reference. Add/remove as the tool list evolves.
> Inspired by DHH's [omaterm](https://github.com/omacom-io/omaterm) + [omadots](https://github.com/omacom-io/omadots). Rebuilt from scratch around Homebrew and mise.

## The Mental Model

- **Native** = things the OS needs to provide (build chain, services, kernel-level)
- **Brew** = standalone CLI binaries (same binary regardless of project)
- **mise** = anything with a version that matters (runtimes + the tools riding on those runtimes)
- **Config-only** = config ships in repo, binary installed manually per environment

---

## Supported Platforms

| Platform | Role | Notes |
|----------|------|-------|
| Arch-based Linux | Primary | Native packages via pacman |
| Debian/Ubuntu-based Linux | Primary | Native packages via apt |
| Red Hat/Fedora-based Linux | Primary | Native packages via dnf |
| macOS | Secondary | Shell/config setup. No full provisioning. Useful for UTM VMs and daily laptop. |

Primary use case: fresh Linux instances — physical boxes, VMs (OrbStack, UTM), VPS.

---

## Repo Structure

```
ivn-term/
├── install.sh                    # Entry point: OS/platform detection, orchestration
├── install/
│   ├── native/
│   │   ├── arch.sh              # pacman: system foundations only
│   │   ├── debian.sh            # apt: system foundations only
│   │   └── fedora.sh            # dnf: system foundations only
│   ├── brew.sh                  # All Homebrew packages — one list, all platforms
│   ├── mise.sh                  # Runtimes + AI/coding tools
│   └── font.sh                  # Nerd Font install (platform-aware)
├── config/
│   ├── shell/
│   │   ├── aliases              # Shared — sourced by bash and zsh
│   │   ├── envs                 # Shared
│   │   ├── functions            # Shared
│   │   ├── inits                # Shared (eval statements for starship, zoxide, fzf, etc.)
│   │   ├── inputrc              # Bash-specific (readline)
│   │   └── zoptions             # Zsh-specific (setopt)
│   ├── tmux/tmux.conf           # flexoki-dark palette
│   ├── nvim/                    # LazyVim + flexoki-dark colorscheme
│   ├── vim/                     # Vim config + flexoki-dark
│   ├── helix/                   # Helix config + flexoki-dark (built-in theme)
│   ├── starship.toml            # flexoki-dark compatible colors
│   ├── git/config
│   ├── mise/config.toml         # Global mise settings
│   ├── yazi/                    # flexoki-dark theme
│   ├── superfile/               # spf config
│   ├── lazygit/config.yml       # flexoki-dark colors
│   ├── btop/btop.conf           # flexoki-dark theme
│   ├── sesh/                    # Sesh config
│   └── ghostty/                 # Config-only: flexoki-dark. No binary installed.
├── bin/
│   ├── ivn-term-refresh         # Re-run installer (overwrites configs)
│   ├── ivn-term-setup           # First-boot wizard: git identity, gh auth, tailscale
│   ├── ivn-term-ssh             # SSH key-based auth setup + disable password auth
│   └── ivn-term-theme           # Optional theme switcher for experimentation
├── .bashrc                      # Sources config/shell/all
└── .zshrc                       # Sources config/shell/all
```

---

## Install Flow

The orchestration sequence in `install.sh`:

1. **Detect platform** — Linux distro (via `/etc/os-release`) or macOS. Set flags for what to run.
2. **Run native script** (Linux only) — `install/native/{arch,debian,fedora}.sh`. Installs system foundations only (~15 packages).
3. **Install Homebrew** — if not already present. Works on both Linux and macOS.
4. **Run `install/brew.sh`** — one package list, identical on every platform. macOS also gets cask packages (font).
5. **Install mise** — if not already present.
6. **Run `install/mise.sh`** — runtimes (Node 22+, Bun, Python, Rust, Go, Zig, Ruby) + AI/coding tools. Identical everywhere.
7. **Install Nerd Font** — `install/font.sh`. macOS: brew cask. Linux: download zip + fc-cache.
8. **Deploy configs** — copy `config/` into `~/.config/`. Set up `.bashrc` / `.zshrc`.
9. **Deploy bin scripts** — copy `bin/` to `~/.local/bin/`, make executable.
10. **Shell choice** — ask which shell to set as default login shell (bash or zsh). Both configured regardless.
11. **Interactive setup** (optional, via gum prompts) — git identity, GitHub CLI auth, Tailscale connection.

### macOS differences

On macOS, step 2 is skipped (no native packages needed — brew handles everything). Step 7 uses `brew install --cask` instead of manual download. Docker is assumed to be installed separately (Docker Desktop). Everything else is identical.

---

## Native (pacman / apt / dnf)

Only things that genuinely need distro integration.

| Package | Why native |
|---------|-----------|
| base-devel / build-essential / @development-tools | Compiler toolchain, system-level |
| git | Foundation, needed before anything else runs |
| sudo | System privilege management |
| openssh-server | System service, needs sshd integration |
| docker (+buildx, compose) | Kernel modules, cgroups, systemd service |
| less | Core pager, often a dependency of other system packages |
| man-db | System man page infrastructure |
| curl, wget, gpg | Bootstrap dependencies — needed to install brew/mise |
| inetutils / net-tools | System networking utilities |
| whois | System networking |
| libssl-dev | System library, build dependency |
| libyaml | System library, Ruby build dependency |
| kitty-terminfo | Terminal info, distro-specific paths |
| rsync | Config deployment, distro-packaged |
| unzip | Archive extraction, distro-packaged |
| fontconfig | Font cache management, system-level |
| zsh | System shell, needs to be available before brew is installed |

---

## Homebrew (macOS-only casks)

| Package | Notes |
|---------|-------|
| font-blex-mono-nerd-font (cask) | macOS only — IBM Plex Mono Nerd Font. Linux uses manual install below |

---

## Manual Install (Linux only)

| Package | Method | Notes |
|---------|--------|-------|
| BlexMono Nerd Font | Download zip → ~/.local/share/fonts/ → fc-cache -fv | Three lines in install script. Brew casks unreliable for fonts on Linux |

---

## Homebrew

Standalone CLI binaries. Same binary everywhere, no distro-specific packaging needed.

### Shell & Terminal
| Package | Notes |
|---------|-------|
| starship | Prompt — works identically on bash and zsh |
| fzf | Fuzzy finder |
| eza | Modern ls |
| zoxide | Smart cd |
| tmux | Terminal multiplexer — will carry custom config |
| sesh | Tmux session manager. Depends on tmux + zoxide (both already in list). Uses fzf/gum for picker. |

### Shell Config Architecture
Bash + zsh. Shared config layer, shell-specific wrappers.

```
config/shell/
  aliases        # Shared — sourced by both
  envs           # Shared — sourced by both
  functions      # Shared — sourced by both
  inits          # Shared — sourced by both (eval statements for starship, zoxide, fzf, etc.)
  inputrc        # Bash-specific (readline)
  zoptions       # Zsh-specific (setopt)
.bashrc          # Sources config/shell/all
.zshrc           # Sources config/shell/all
```

Bootstrap asks which shell to set as default login shell. Both are installed and configured regardless.
Bash is always there (Linux default). zsh installed via brew for consistency.

### File Managers
| Package | Notes |
|---------|-------|
| yazi | Fast TUI file manager (Rust). Optional deps: ffmpeg, p7zip, fd, ripgrep, poppler, ImageMagick — add as needed |
| superfile (spf) | Modern multi-pane TUI file manager (Go). Needs Nerd Font for icons |

### Editors
| Package | Notes |
|---------|-------|
| neovim | Primary editor — custom config over LazyVim |
| vim | Adding (not in DHH's setup) |
| helix | Adding (not in DHH's setup) |

### System Monitoring & Utilities
| Package | Notes |
|---------|-------|
| btop | System monitor |
| jq | JSON processor |
| gum | Interactive CLI prompts |
| tldr | Simplified man pages |

### Development Tools
| Package | Notes |
|---------|-------|
| lazygit | Git TUI |
| lazydocker | Docker TUI |
| gh | GitHub CLI |
| luarocks | Lua package manager (neovim plugins) |
| clang | C/C++ compiler |
| llvm | Compiler infrastructure |

### Language Companion Tools (standalone binaries that work WITH a language but don't need its runtime to run)
| Package | Language | Notes |
|---------|----------|-------|
| uv | Python | Package manager/installer. Standalone Rust binary |
| ruff | Python | Linter/formatter. Standalone Rust binary |
| ty | Python | Type checker. Standalone Rust binary |


### Network
| Package | Notes |
|---------|-------|
| tailscale | VPN/mesh networking |

---

## mise

Runtimes and tools that ride on those runtimes.

### Runtimes & Language Ecosystems
| Runtime | Companion tools | Notes |
|---------|----------------|-------|
| node (22+) | npm (bundled) | Floor set by codex-cli. npm comes with Node. |
| bun | — | Needed for oh-my-pi. Also a fast npm-compatible runtime/bundler. |
| python | uv, ruff, ty (via brew) | mise manages the Python version. Companion tools are standalone Rust binaries in brew tier. uv replaces pip/venv. |
| rust | cargo (bundled), rustup | mise can manage via rustup backend. cargo comes with the toolchain. |
| go | — | mise manages Go versions. No separate companion tools needed for bootstrap. |
| zig | — | mise manages zig versions. Consistent with all other language runtimes. |
| ruby | — | General use. |
| swift | — | Lower priority — primarily macOS. mise can manage it on Linux but ecosystem support is thinner. |

### AI/Coding Tools (npm-based, all need Node)
| Package | npm name | Min Node | Notes |
|---------|----------|----------|-------|
| claude-code | @anthropic-ai/claude-code | 18+ | Self-updating |
| codex-cli | @openai/codex | 22+ | Sets the Node floor |
| gemini-cli | @google/gemini-cli | 18+ | Google OAuth |
| opencode | opencode-ai | — | Self-updating |
| pi | @mariozechner/pi-coding-agent | 20.6+ | OAuth login |
| oh-my-pi | @oh-my-pi/pi-coding-agent | — | Uses Bun runtime, npm installable |

### Install method for AI tools
Either:
- `mise use -g npm:@openai/codex` (mise manages both Node and the tool)
- Or: mise provides Node globally, then `npm install -g` as a separate step

Both work. The first is cleaner for the bootstrap script.

---

## Config-Only Tier

Tools where the config ships with the repo but the binary is NOT installed by the bootstrap. Install manually per environment as needed. The config is ready and waiting.

| Tool | Config location | Notes |
|------|----------------|-------|
| ghostty | config/ghostty/ | Flexoki-dark theme. Install binary manually if needed. |
| *(add more as they come to mind)* | | |

---

## Flexoki-Dark Theme Map

Flexoki-dark is the default theme. No theme picker on first install.

### Theming strategy: terminal-first ANSI passthrough

Following the omaterm/omadots approach: most tools use ANSI named colors and inherit their palette from the terminal emulator. Flexoki-dark is set once at the terminal level (ghostty config defines the ANSI palette), and everything else picks it up automatically. Only neovim has its own colorscheme.

### ANSI passthrough tools (inherit from terminal — do NOT hard-code flexoki colors):

| Tool | Config file | How theme is applied |
|------|------------|---------------------|
| tmux | config/tmux/tmux.conf | ANSI named colors (`blue`, `black`, `brightblack`, `default`). `bg=default`. |
| starship | config/starship.toml | ANSI named colors (`cyan`, `red`). No hex. |
| btop | config/btop/btop.conf | `color_theme = "TTY"`, `force_tty = true`. Pure ANSI. |
| lazygit | config/lazygit/config.yml | Empty config — uses defaults (ANSI). |

### Tools with their own colorscheme:

| Tool | Config file | How theme is applied |
|------|------------|---------------------|
| neovim | config/nvim/ | Colorscheme plugin + LazyVim config. Transparency plugin strips backgrounds so terminal BG bleeds through. |
| ghostty | config/ghostty/ | Flexoki-dark ANSI palette (hex values). Config-only — no binary. This is where the palette is defined. |

### New tools (not in omaterm/omadots — need configs):

| Tool | Config file | How theme is applied |
|------|------------|---------------------|
| vim | config/vim/ | Flexoki-dark colorscheme in vimrc |
| helix | config/helix/config.toml | `theme = "flexoki_dark"` (built-in) |
| yazi | config/yazi/ | TBD — research ANSI support vs theme file |
| superfile | config/superfile/ | TBD — research ANSI support vs theme file |

The optional `ivn-term-theme` script allows switching neovim's colorscheme for experimentation, but flexoki-dark is always the default.

---

## Bin Scripts

All scripts use `gum` for interactive prompts. Installed to `~/.local/bin/`.

| Script | Purpose |
|--------|---------|
| `ivn-term-refresh` | Re-run the installer to pick up new packages or overwrite configs. Prompts for confirmation. |
| `ivn-term-setup` | First-boot wizard. Runs once (marker file). Prompts for: git identity, GitHub CLI auth (`gh auth login`), Tailscale connection. |
| `ivn-term-ssh` | Add SSH public key for remote access. Optionally disables password auth and restarts sshd. |
| `ivn-term-theme` | Switch Neovim colorscheme (and potentially other tools). Saves selection to `~/.config/ivn-term/nvim.theme`. Default: flexoki-dark. |

Adapted from DHH's omaterm bin scripts. Renamed with `ivn-term-` prefix.

---

## Per-Project Overrides

The bootstrap sets global defaults for all runtimes and tools. Per-project overrides are handled by mise via `.mise.toml` in any project directory. This means:
- A project can pin a different Node version, Python version, or any runtime
- Tool versions can be scoped to a project without affecting the global setup
- No changes to the bootstrap needed — mise handles this natively

---

## AI/Coding Tool Context

The AI tools serve two purposes:
1. **Direct use** — claude-code, codex-cli, gemini-cli, opencode as standalone coding agents
2. **Testing harnesses** — pi and oh-my-pi use OAuth from claude-code, codex-cli, and gemini-cli. They're installed because they provide powerful testing/harness capabilities alongside the primary agents.

---

## Decision Log

| Date | Decision | Reasoning |
|------|----------|-----------|
| 2026-03-27 | Three-tier split: native / brew / mise | Native for OS-level, brew for standalone binaries, mise for runtimes + runtime-dependent tools. Eliminates distro-specific install paths for ~20 packages. |
| 2026-03-27 | Astral tools (uv, ruff, ty) → brew | Standalone Rust binaries, don't need Python to run. Per-project versioning via mise possible later if needed. |
| 2026-03-27 | Node 22+ as runtime floor | codex-cli requires it. All other AI tools work with 18-20+, so 22 covers everything. |
| 2026-03-27 | Bun as additional runtime | oh-my-pi needs it. mise handles Bun cleanly. |
| 2026-03-27 | Full language ecosystem: JS/TS, Python, Rust, Go, Zig, Ruby, Swift | All runtimes via mise. Companion tools that are standalone binaries (uv, ruff, ty) go in brew. Tools bundled with the runtime (npm, cargo) come for free. Swift is lower priority on Linux. |
| 2026-03-27 | Zig → mise, not brew | Consistent with other language runtimes. Was duplicated in both brew and mise — removed from brew. |
| 2026-03-27 | zsh → native, not brew | System shell installed via native packages on Linux (before brew exists). Built-in on macOS. Was duplicated in both native and brew — removed from brew. |
| 2026-03-27 | Bash + zsh, no fish | Both shells configured with shared config layer (aliases, envs, functions, inits). Shell-specific files for readline/zoptions. Bootstrap asks which to set as default. Fish dropped — POSIX-incompatible syntax means double maintenance for no real gain. |
| 2026-03-27 | Single repo structure | Installer + dotfiles in one repo. Installer is simple enough (native scripts are tiny, brew.sh and mise.sh are universal). One place to maintain. |
| 2026-03-27 | Flexoki-dark as default theme | Baked into all configs (nvim, tmux, starship, yazi, btop, lazygit, helix). No theme picker on install — just works. Optional theme-switch script kept for experimentation. |
| 2026-03-27 | Bin scripts from DHH's setup | Keep all four concepts (refresh, setup, ssh, theme), rename to project name. Setup = first-boot wizard (git id, gh auth, tailscale). SSH = key-based auth setup. Refresh = re-run installer. Theme = optional switcher. |
| 2026-03-27 | BlexMono Nerd Font (IBM Plex Mono) | macOS: brew cask. Linux: manual download + fc-cache (brew casks unreliable for fonts on Linux). Required by superfile, yazi icons, starship glyphs. |
| 2026-03-27 | Ghostty terminal — config only | Config shipped in repo (config/ghostty/) with flexoki-dark. Binary NOT installed by bootstrap — manual install if needed. Avoids the platform mess entirely. |
