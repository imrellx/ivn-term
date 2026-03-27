# Package Strategy — 2026-03-27

> Living reference. Add/remove as the tool list evolves.

## The Mental Model

- **Native** = things the OS needs to provide (build chain, services, kernel-level)
- **Brew** = standalone CLI binaries (same binary regardless of project)
- **mise** = anything with a version that matters (runtimes + the tools riding on those runtimes)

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
| ~~ghostty~~ | NOT installed by bootstrap. Config only — shipped in config/ghostty/ with flexoki-dark theme. Install binary manually if needed. |

---

## Homebrew (macOS-only casks)

| Package | Notes |
|---------|-------|
| ghostty (cask) | macOS only — Linux uses native packages above |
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
| zsh | Install via brew on Linux (macOS has it by default). User's primary shell. |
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
| zig | Zig | Zig compiler — single binary, no dependencies. brew handles it cleanly |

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
| zig | — (compiler via brew) | mise can manage zig versions too. Alternatively zig is a single binary — brew works fine. Pick one. |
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

## Decision Log

| Date | Decision | Reasoning |
|------|----------|-----------|
| 2026-03-27 | Three-tier split: native / brew / mise | Native for OS-level, brew for standalone binaries, mise for runtimes + runtime-dependent tools. Eliminates distro-specific install paths for ~20 packages. |
| 2026-03-27 | Astral tools (uv, ruff, ty) → brew | Standalone Rust binaries, don't need Python to run. Per-project versioning via mise possible later if needed. |
| 2026-03-27 | Node 22+ as runtime floor | codex-cli requires it. All other AI tools work with 18-20+, so 22 covers everything. |
| 2026-03-27 | Bun as additional runtime | oh-my-pi needs it. mise handles Bun cleanly. |
| 2026-03-27 | Full language ecosystem: JS/TS, Python, Rust, Go, Zig, Ruby, Swift | All runtimes via mise. Companion tools that are standalone binaries (uv, ruff, ty, zig) go in brew. Tools bundled with the runtime (npm, cargo) come for free. Swift is lower priority on Linux. |
| 2026-03-27 | Zig placement TBD | Could be brew (single binary) or mise (version management). Either works — decide when building the script. |
| 2026-03-27 | Bash + zsh, no fish | Both shells configured with shared config layer (aliases, envs, functions, inits). Shell-specific files for readline/zoptions. Bootstrap asks which to set as default. Fish dropped — POSIX-incompatible syntax means double maintenance for no real gain. |
| 2026-03-27 | Single repo structure | Installer + dotfiles in one repo. Installer is simple enough (native scripts are tiny, brew.sh and mise.sh are universal). One place to maintain. |
| 2026-03-27 | Flexoki-dark as default theme | Baked into all configs (nvim, tmux, starship, yazi, btop, lazygit, helix). No theme picker on install — just works. Optional theme-switch script kept for experimentation. |
| 2026-03-27 | Bin scripts from DHH's setup | Keep all four concepts (refresh, setup, ssh, theme), rename to project name. Setup = first-boot wizard (git id, gh auth, tailscale). SSH = key-based auth setup. Refresh = re-run installer. Theme = optional switcher. |
| 2026-03-27 | BlexMono Nerd Font (IBM Plex Mono) | macOS: brew cask. Linux: manual download + fc-cache (brew casks unreliable for fonts on Linux). Required by superfile, yazi icons, starship glyphs. |
| 2026-03-27 | Ghostty terminal — config only | Config shipped in repo (config/ghostty/) with flexoki-dark. Binary NOT installed by bootstrap — manual install if needed. Avoids the platform mess entirely. |
