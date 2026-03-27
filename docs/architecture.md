# ivn-term Architecture

> Written for a maintainer coming back to this in 6 months.
> Last updated: 2026-03-27.

---

## Table of Contents

1. [The Four-Tier Package Model](#1-the-four-tier-package-model)
2. [Install Flow](#2-install-flow)
3. [Repo Structure](#3-repo-structure)
4. [Shell Config Architecture](#4-shell-config-architecture)
5. [Theming: Terminal-First ANSI Passthrough](#5-theming-terminal-first-ansi-passthrough)
6. [Platform Matrix](#6-platform-matrix)
7. [Sub-script Contract](#7-sub-script-contract)
8. [Idempotency](#8-idempotency)
9. [Design Decisions](#9-design-decisions)

---

## 1. The Four-Tier Package Model

Every tool in ivn-term falls into exactly one of four tiers. The tier determines
how it gets installed and why.

```
+-------------------+     +-------------------+     +-------------------+     +-------------------+
|      NATIVE       |     |       BREW        |     |       MISE        |     |   CONFIG-ONLY     |
|  (pacman/apt/dnf) |     |   (Homebrew)      |     |  (mise use -g)    |     |  (no binary)      |
|                   |     |                   |     |                   |     |                   |
| OS-level services | --> | Standalone CLI    | --> | Runtimes + tools  | --> | Config ships,     |
| build toolchain   |     | binaries, same    |     | with versions     |     | binary installed  |
| kernel modules    |     | everywhere        |     | that matter       |     | manually          |
+-------------------+     +-------------------+     +-------------------+     +-------------------+
```

### Native (pacman / apt / dnf)

Things that genuinely need distro integration: build toolchains
(`build-essential`, `base-devel`), system services (Docker with cgroups/systemd,
`openssh-server`), system libraries (`libssl-dev`, `libyaml-dev`), and bootstrap
dependencies (`git`, `curl`, `gpg` -- needed before brew or mise can run).

About 15 packages per distro. Three distro-specific scripts, each tiny.

### Brew (Homebrew)

Standalone CLI binaries that work identically on every platform. One package
list, no distro branching. This is the bulk of the tooling: editors (neovim,
vim, helix), shell tools (starship, fzf, eza, zoxide, tmux), file managers
(yazi, superfile), dev tools (lazygit, gh, jq), language companion tools that
are standalone Rust binaries (uv, ruff, ty), and zig.

Decision criterion: if it is a single binary (or small binary package) that does
not need kernel integration or version-per-project management, it goes in brew.

### mise

Runtimes and tools that ride on those runtimes. Node 22+, Bun, Python, Rust, Go,
Zig, Ruby, Swift -- all managed by mise for version control. AI/coding tools
(claude-code, codex-cli, gemini-cli, opencode, pi, oh-my-pi) are installed as
npm globals via `mise use -g npm:<package>`, which ties them to the mise-managed
Node.

Decision criterion: if the tool has a version that matters per-project (or
depends on a runtime that does), it goes in mise.

### Config-only

The config ships in the repo, but the binary is not installed by the bootstrap.
Currently just Ghostty -- the terminal emulator config (with the Flexoki-dark
ANSI palette) lives in `config/ghostty/`, but the Ghostty binary is installed
manually per environment. This avoids platform-specific install headaches for
tools where the config is the valuable part.

### Placing a new tool

Ask in order:

1. Does it need kernel modules, systemd, or distro package dependencies? --> **Native**
2. Is it a standalone binary, same everywhere, no version-per-project? --> **Brew**
3. Is it a runtime, or does it ride on a runtime (npm/pip/cargo global)? --> **mise**
4. Do we only need the config, not the binary? --> **Config-only**

---

## 2. Install Flow

`install.sh` orchestrates an 11-step sequence. Three pre-flight checks run
before the steps begin.

### Pre-flight

```
check_not_root()    -- Homebrew refuses root; user-level configs go to wrong place
ensure_git()        -- git may not exist on bare systems; install via system PM
resolve_repo_dir()  -- find or clone the repo (see below)
```

**Repo resolution** (`resolve_repo_dir`) handles three scenarios:

1. `IVN_TERM_DIR` is set explicitly in the environment -- use it.
2. Script is running from a cloned repo (detected via sibling `install/` or
   `config/` dirs) -- use the script's own directory.
3. Curl-pipe install (`curl | bash`) -- clone to `~/.ivn-term`, or `git pull`
   if already cloned.

### The 11 steps

```
Step  1: Detect platform          Sets PLATFORM (linux/macos) and DISTRO (arch/debian/fedora/macos)
Step  2: Native packages          Linux only. Runs install/native/{distro}.sh
Step  3: Install Homebrew         Guard: command_exists brew. Linux + macOS.
Step  4: Brew packages            Runs install/brew.sh. One list, all platforms.
Step  5: Install mise             Guard: command_exists mise.
Step  6: mise runtimes            Runs install/mise.sh. Runtimes + AI tools.
Step  7: Nerd Font                Runs install/font.sh. macOS: cask. Linux: download + fc-cache.
Step  8: Deploy configs           rsync config/ to ~/.config/. Deploy .bashrc/.zshrc with backup.
Step  9: Deploy bin scripts       Copy bin/ to ~/.local/bin/, chmod +x.
Step 10: Shell choice             Interactive: pick bash or zsh as login shell. Both configured.
Step 11: Interactive setup        Optional: git identity, gh auth, tailscale (via ivn-term-setup).
```

### Dependency chain

```
                    +-----+
                    |  1  | detect_platform
                    +--+--+
                       |
                 +-----+-----+
                 |           |
              +--+--+     (macos
              |  2  |      skips)
              +--+--+
                 |
              +--+--+
              |  3  | install homebrew
              +--+--+
                 |
              +--+--+
              |  4  | brew packages (needs brew from step 3)
              +--+--+
                 |
              +--+--+
              |  5  | install mise
              +--+--+
                 |
              +--+--+
              |  6  | mise runtimes (needs mise from step 5, node for AI tools)
              +--+--+
                 |
              +--+--+
              |  7  | nerd font (needs brew on macOS, curl on Linux)
              +--+--+
                 |
              +--+--+
              |  8  | deploy configs (independent of package steps)
              +--+--+
                 |
              +--+--+
              |  9  | deploy bin scripts (independent)
              +--+--+
                 |
              +--+--+
              | 10  | shell choice (needs zsh from step 4, gum from step 4)
              +--+--+
                 |
              +--+--+
              | 11  | interactive setup (needs gum from step 4, bin scripts from step 9)
              +--+--+
```

Steps 1-7 form the package installation pipeline and must run in order. Steps
8-9 are config deployment and could theoretically run earlier, but ordering them
after packages means tools like rsync are available. Steps 10-11 are interactive
and run last.

---

## 3. Repo Structure

```
ivn-term/
|-- install.sh                        # Entry point: pre-flight + 11-step orchestration
|-- install/
|   |-- native/
|   |   |-- arch.sh                   # pacman: ~15 system packages
|   |   |-- debian.sh                 # apt: ~15 system packages + docker post-install
|   |   +-- fedora.sh                 # dnf: ~15 system packages
|   |-- brew.sh                       # One package list, all platforms (~30 packages)
|   |-- mise.sh                       # Runtimes (8) + AI tools (6) via mise use -g
|   +-- font.sh                       # BlexMono Nerd Font (cask on macOS, download on Linux)
|
|-- config/
|   |-- shell/
|   |   |-- aliases                   # Shared: eza, git, docker, editor aliases
|   |   |-- envs                      # Shared: EDITOR, XDG dirs, PATH, brew shellenv
|   |   |-- functions                 # Shared: mkcd, extract, port
|   |   |-- inits                     # Shared: eval statements (starship, zoxide, fzf, mise)
|   |   |-- inputrc                   # Bash-only: readline settings
|   |   +-- zoptions                  # Zsh-only: setopt, history config
|   |-- tmux/tmux.conf                # ANSI passthrough colors
|   |-- nvim/                         # LazyVim + flexoki-dark colorscheme
|   |-- vim/                          # Vim config + flexoki-dark
|   |-- helix/                        # theme = "flexoki_dark" (built-in)
|   |-- starship.toml                 # ANSI named colors
|   |-- git/config                    # Git settings
|   |-- mise/config.toml              # Global mise settings
|   |-- yazi/                         # File manager config
|   |-- superfile/                    # File manager config
|   |-- lazygit/config.yml            # ANSI defaults
|   |-- btop/btop.conf                # color_theme = "TTY", force_tty = true
|   |-- sesh/                         # Tmux session manager config
|   +-- ghostty/config                # Flexoki-dark ANSI palette (hex). Config-only tier.
|
|-- bin/
|   |-- ivn-term-refresh              # Re-run installer (overwrites configs)
|   |-- ivn-term-setup                # First-boot wizard: git identity, gh auth, tailscale
|   |-- ivn-term-ssh                  # SSH key + disable password auth
|   +-- ivn-term-theme                # Optional neovim theme switcher
|
|-- .bashrc                           # Minimal: sources envs, aliases, functions, inits, sets INPUTRC
|-- .zshrc                            # Minimal: sources envs, aliases, functions, zoptions, inits
|-- CLAUDE.md                         # Project conventions for AI agents
|-- DECISIONS.md                      # Decision log with dates and rationale
|-- CHANGELOG.md                      # Notable changes (Keep a Changelog format)
+-- plans/                            # Planning docs, specs, QA plans
    +-- package-strategy.md           # Living reference for the four-tier model
```

---

## 4. Shell Config Architecture

### The shared layer

Both bash and zsh source the same four files in the same order:

```
~/.config/shell/envs        Environment variables, PATH, brew shellenv
~/.config/shell/aliases      Shell aliases (eza, git, docker, editor)
~/.config/shell/functions    Utility functions (mkcd, extract, port)
~/.config/shell/inits        Tool initializations (eval statements)
```

The `inits` file detects the current shell (`$BASH_VERSION` / `$ZSH_VERSION`)
and passes the correct shell name to each tool's init command. This is where
starship, zoxide, fzf, and mise are activated.

### Shell-specific files

- **inputrc** (bash only): Readline settings -- case-insensitive completion,
  colored stats. Referenced via `export INPUTRC=~/.config/shell/inputrc` in
  `.bashrc`.
- **zoptions** (zsh only): `setopt` calls -- auto_cd, correct, extended_glob,
  no_beep, history dedup/sharing. Also sets HISTFILE to XDG-compliant location.

### The rc files

`.bashrc` and `.zshrc` are deliberately minimal -- about 6 lines each. They
source the shared files and add their one shell-specific file (inputrc for bash,
zoptions for zsh). This means nearly all config is shared, and the rc files
themselves are just sourcing stubs.

```
.bashrc:   envs -> aliases -> functions -> inits + INPUTRC
.zshrc:    envs -> aliases -> functions -> zoptions -> inits
```

### Why no fish

Fish uses non-POSIX syntax. Supporting it would mean maintaining a parallel set
of aliases, envs, and functions in fish syntax. The gain is negligible for this
project -- bash and zsh cover all target environments.

---

## 5. Theming: Terminal-First ANSI Passthrough

This is the key architectural insight borrowed from DHH's omaterm/omadots.

### How it works

Most CLI tools use ANSI named colors (red, blue, brightblack, etc.) rather than
hard-coded hex values. The terminal emulator maps those ANSI names to specific
colors. By defining the Flexoki-dark palette once in the Ghostty config, every
tool that uses ANSI names automatically picks up the right colors.

```
+------------------+
|  ghostty/config  |  <-- Flexoki-dark hex palette defined here
|  (ANSI 0-15)     |      (the single source of truth)
+--------+---------+
         |
         | ANSI color names flow down
         |
    +----+----+----+----+----+
    |    |    |    |    |    |
  tmux  star  btop lazy  ...   <-- Tools reference "blue", "black", "default"
        ship       git         <-- Terminal resolves to Flexoki-dark hex
```

Changing the terminal theme changes the entire stack at once. No per-tool
reconfiguration needed.

### Tool categorization by theming strategy

**ANSI passthrough** -- inherit from terminal, do NOT hard-code colors:

| Tool | How | Config detail |
|------|-----|---------------|
| tmux | ANSI named colors | `blue`, `black`, `brightblack`, `default`, `bg=default` |
| starship | ANSI named colors | `cyan`, `red` -- no hex values |
| btop | TTY mode | `color_theme = "TTY"`, `force_tty = true` |
| lazygit | ANSI defaults | Empty/minimal config, uses terminal colors |

**Own colorscheme** -- defines its own colors:

| Tool | How | Config detail |
|------|-----|---------------|
| ghostty | Hex palette | Defines ANSI 0-15 as Flexoki-dark. This IS the palette source. |
| neovim | Colorscheme plugin | Flexoki-dark via LazyVim. Transparency plugin strips backgrounds so terminal BG bleeds through. |

**Built-in theme** -- uses a theme name the tool ships with:

| Tool | How | Config detail |
|------|-----|---------------|
| helix | Built-in theme | `theme = "flexoki_dark"` in config.toml |

**Config TBD or no theming**:

| Tool | Status |
|------|--------|
| vim | Flexoki-dark colorscheme in vimrc |
| yazi | Research needed: ANSI support vs theme file |
| superfile | Research needed: ANSI support vs theme file |

### The neovim exception

Neovim is the only tool that gets a hard-coded colorscheme. It runs a
transparency plugin that strips background colors, allowing the terminal
background to bleed through. This keeps the background consistent with every
other tool while giving neovim full syntax highlighting control.

### Switching themes

The optional `ivn-term-theme` bin script can switch neovim's colorscheme for
experimentation. But flexoki-dark is the baked-in default. To change the
*entire* stack's theme, you would change the Ghostty ANSI palette -- everything
else follows automatically.

---

## 6. Platform Matrix

| Step | Arch Linux | Debian/Ubuntu | Fedora/RHEL | macOS |
|------|-----------|---------------|-------------|-------|
| 1. Detect platform | `arch` | `debian` | `fedora` | `macos` |
| 2. Native packages | `pacman -S` | `apt-get install` | `dnf install` | **Skipped** |
| 3. Homebrew | Linuxbrew | Linuxbrew | Linuxbrew | /opt/homebrew or /usr/local |
| 4. Brew packages | Same list | Same list | Same list | Same list |
| 5. mise | Same | Same | Same | Same |
| 6. mise runtimes | Same | Same | Same | Same |
| 7. Nerd Font | Download zip + fc-cache | Download zip + fc-cache | Download zip + fc-cache | `brew install --cask` |
| 8. Deploy configs | Same | Same | Same | Same |
| 9. Deploy bin | Same | Same | Same | Same |
| 10. Shell choice | Same | Same | Same | Same |
| 11. Interactive setup | Same | Same | Same | Same |

### macOS-specific notes

- **Step 2 is skipped entirely.** Brew handles everything that native packages
  would provide on Linux. There is no `install/native/macos.sh`.
- **Font install** uses `brew install --cask font-blex-mono-nerd-font` instead
  of the manual download path. Brew casks are reliable for fonts on macOS but
  not on Linux.
- **Docker** is not installed. Docker Desktop is a separate manual install on
  macOS (it is a full VM, not a native service).
- **Homebrew location** varies: `/opt/homebrew` on Apple Silicon,
  `/usr/local` on Intel. The `envs` file handles both.

---

## 7. Sub-script Contract

`install.sh` exports three environment variables before calling any sub-script:

| Variable | Values | Set by |
|----------|--------|--------|
| `IVN_TERM_DIR` | Absolute path to repo root | `resolve_repo_dir()` |
| `PLATFORM` | `linux` or `macos` | `detect_platform()` |
| `DISTRO` | `arch`, `debian`, `fedora`, or `macos` | `detect_platform()` |

### What sub-scripts can assume

- **bash is available.** All sub-scripts use `#!/usr/bin/env bash` and `set -euo pipefail`.
- **`PLATFORM` is set** (or can be derived from `uname` as a fallback -- both
  `brew.sh` and `font.sh` include this fallback).
- **`IVN_TERM_DIR` is set** when called from install.sh. Sub-scripts use it to
  find sibling files.
- **Internet access exists.** Package managers need it. No offline mode.
- **sudo is available.** Native scripts use it for system package installs and
  service management.
- **The user is not root.** `check_not_root()` enforces this before any step runs.

### What sub-scripts must NOT assume

- That other sub-scripts have already run (except where the dependency chain
  guarantees it -- e.g., `brew.sh` can assume brew is installed because step 3
  runs before step 4).
- That any particular tool is in PATH unless it was installed in an earlier step.

---

## 8. Idempotency

The installer is designed to be re-run safely. Three patterns are used:

### 1. Guard clause (`command_exists`)

Used for installing tools themselves. If the tool already exists, skip the
install entirely.

```bash
# install.sh, step 3
command_exists brew && return

# install.sh, step 5
command_exists mise && return

# font.sh (Linux path)
fc-list | grep -qi "BlexMono" && exit 0
```

### 2. Delegation to sub-tools

Brew and mise handle idempotency internally. `brew install` on an
already-installed package is a no-op. `mise use -g` on an already-active version
is a no-op. The sub-scripts do not need their own guards for individual packages.

```bash
# brew.sh -- brew install skips already-installed packages
brew install "${PACKAGES[@]}"

# mise.sh -- mise use -g skips already-active versions
mise use -g "node@22"
```

### 3. Overwrite-is-correct (configs)

Config deployment uses `rsync -a` and `cp`, which overwrite existing files.
This is intentional -- the repo configs are the source of truth. If the user
has modified a config locally, the installer overwrites it.

One safeguard: `.bashrc` and `.zshrc` get backed up to `.bashrc.pre-ivn-term`
if they exist and were not previously deployed by ivn-term (detected via the
`# managed by ivn-term` marker comment).

```bash
# install.sh, step 8
rsync -a "$config_src/" "$HOME/.config/"

# .bashrc/.zshrc: back up if not already ours
if [[ -f "$dest" ]] && ! grep -q "$ivn_marker" "$dest"; then
  cp "$dest" "${dest}.pre-ivn-term"
fi
```

---

## 9. Design Decisions

Key decisions from `DECISIONS.md`, summarized with rationale.

### Four-tier package model (not three)

Originally conceived as three tiers (native/brew/mise). The config-only tier was
added for Ghostty -- where the config is valuable but the binary install is a
platform-specific mess best handled manually. This keeps the installer focused
on what it can do reliably.

### Single repo (not split like DHH's omaterm/omadots)

DHH splits the installer (omaterm) from the dotfiles (omadots). ivn-term
combines them. The brew/mise approach makes the installer simple enough that
splitting adds complexity for no gain. Configs live next to the install logic
that deploys them.

### Bash + zsh, no fish

Fish uses non-POSIX syntax. Supporting it means maintaining parallel config
files for aliases, envs, and functions. The shared-layer approach only works
because bash and zsh share enough syntax. Fish would break this.

### Terminal-first theming via ANSI passthrough

Define the color palette once in the terminal emulator. Tools use ANSI named
colors and inherit. Only neovim gets a hard-coded colorscheme (with transparency
so the terminal background shows through). Changing the terminal theme changes
everything at once.

### Flexoki-dark as default theme, no picker on install

The theme is baked into all configs. A theme picker would add complexity for
a marginal benefit. The optional `ivn-term-theme` script covers experimentation
use cases.

### Configs based on omaterm/omadots, not from scratch

All configs are pulled from DHH's repos as the base, then adapted. Tools not in
those repos (yazi, superfile, helix, vim, sesh, ghostty) get new configs.

### Node 22+ as runtime floor

codex-cli requires Node 22. All other AI tools work with 18-20+. Setting the
floor at 22 covers everything with one version.

### BlexMono Nerd Font

IBM Plex Mono, Nerd Font patched. macOS gets it via brew cask. Linux gets a
manual download because brew casks are unreliable for fonts on Linux. Required
by superfile, yazi icons, and starship glyphs.

### Ghostty -- config only, no binary

The Ghostty config ships (with the Flexoki-dark palette that is the source of
truth for theming). The binary is not installed. Ghostty's install story varies
by platform, and the config is the part that matters for the theming
architecture.
