# ivn-term Operations Guide

Day-2 operations: how to work with your ivn-term environment after initial setup.

---

## Table of Contents

1. [Setting Up a New Machine](#1-setting-up-a-new-machine)
2. [Updating Your Setup](#2-updating-your-setup)
3. [Adding a New Package](#3-adding-a-new-package)
4. [Per-Project Runtime Overrides](#4-per-project-runtime-overrides)
5. [Changing Themes](#5-changing-themes)
6. [SSH Setup](#6-ssh-setup)
7. [Shell Customization](#7-shell-customization)
8. [Troubleshooting](#8-troubleshooting)
9. [Bin Scripts Reference](#9-bin-scripts-reference)

---

## 1. Setting Up a New Machine

### Option A: curl one-liner (fresh box, no clone)

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USER/ivn-term/main/install.sh | bash
```

This clones the repo to `~/.ivn-term` and runs the full installer.

### Option B: clone and run locally

```bash
git clone https://github.com/YOUR_USER/ivn-term.git ~/.ivn-term
cd ~/.ivn-term
./install.sh
```

### What the installer does

The installer runs 11 steps in order:

1. Detects your platform (Arch, Debian/Ubuntu, Fedora/RHEL, or macOS).
2. Installs native system packages (Linux only -- build tools, docker, openssh, etc.).
3. Installs Homebrew if not present.
4. Installs all Homebrew packages (CLI tools, editors, language companions).
5. Installs mise if not present.
6. Installs runtimes via mise (Node 22, Bun, Python, Rust, Go, Zig, Ruby, Swift) and npm-based AI tools (claude-code, codex-cli, gemini-cli, opencode, pi, oh-my-pi).
7. Installs BlexMono Nerd Font (brew cask on macOS, manual download on Linux).
8. Deploys all configs from `config/` into `~/.config/`. Deploys `.bashrc` and `.zshrc` (backs up existing files first).
9. Copies bin scripts to `~/.local/bin/`.
10. Asks which shell to set as default (bash or zsh).
11. Optionally runs first-boot setup (git identity, GitHub CLI auth, Tailscale).

Do not run as root. The script uses `sudo` where needed.

### After install

1. **Open a new terminal session** to pick up all changes.
2. Run `ivn-term-setup` if you skipped the interactive setup during install. It configures git identity, authenticates with GitHub CLI, and connects Tailscale.
3. Set your terminal emulator font to BlexMono Nerd Font (IBM Plex Mono).

---

## 2. Updating Your Setup

### How do I pull the latest changes and re-apply everything?

Run:

```bash
ivn-term-refresh
```

This script:

1. Asks for confirmation (uses gum for the prompt).
2. Pulls the latest changes from the repo via `git pull --ff-only`.
3. Re-runs `install.sh` from start to finish.

This is idempotent. Already-installed packages are skipped. Configs are overwritten with the latest versions from the repo (shell rc files that weren't created by ivn-term are backed up first).

### When to use it

- After you edit package lists or configs in the repo and want to apply them.
- After pulling someone else's changes.
- After adding a new tool to `install/brew.sh` or `install/mise.sh`.

The repo location defaults to `~/.ivn-term`. Override with the `IVN_TERM_DIR` environment variable if your clone is elsewhere.

---

## 3. Adding a New Package

ivn-term uses a four-tier model. Where you add a package depends on what kind of thing it is.

### System-level (kernel modules, services, build deps)

Add it to the native script for each distro you support:

- `install/native/arch.sh` (pacman)
- `install/native/debian.sh` (apt)
- `install/native/fedora.sh` (dnf)

Examples: docker, openssh-server, build-essential, system libraries.

### Standalone CLI binary (same binary everywhere, no runtime dependency)

Add the formula name to the `PACKAGES` array in `install/brew.sh`:

```bash
PACKAGES=(
  # ...existing packages...
  your-new-tool
)
```

Examples: ripgrep, fd, bat, httpie. Also standalone Rust/Go binaries like uv, ruff.

### Runtime or version-managed tool

Add it to `install/mise.sh`.

For a runtime:

```bash
runtimes=(
  # ...existing runtimes...
  "deno@latest"
)
```

For an npm-based tool:

```bash
ai_tools=(
  # ...existing tools...
  "npm:your-tool-name"
)
```

Examples: Node, Python, Rust, Go (runtimes). claude-code, codex-cli (npm tools that ride on Node).

### Config-only (binary not installed, config ships with repo)

Add your config files under `config/your-tool/`. The installer copies everything in `config/` to `~/.config/` via rsync.

No install script changes needed. The config is ready and waiting for whenever the binary gets installed manually.

Examples: Ghostty (terminal emulator config ships in repo, binary installed separately).

### After adding a package

Run `ivn-term-refresh` to apply changes, or run the individual install script directly:

```bash
bash install/brew.sh      # just brew packages
bash install/mise.sh      # just mise runtimes/tools
```

---

## 4. Per-Project Runtime Overrides

### How do I pin a different version for a specific project?

Create a `.mise.toml` in your project directory:

```toml
[tools]
node = "20"
python = "3.11"
```

When you `cd` into that directory, mise automatically activates those versions. When you leave, it reverts to your global versions.

### How do I add a project-specific tool?

```toml
[tools]
node = "22"
terraform = "1.7"
```

Any tool mise supports can be scoped to a project this way.

### Useful commands

```bash
mise ls              # show active tool versions
mise use node@20     # set version for current directory (writes .mise.toml)
mise install         # install all versions in .mise.toml
mise trust           # trust a new .mise.toml (required on first use in a directory)
```

No changes to the ivn-term repo are needed for per-project overrides. mise handles this natively.

---

## 5. Changing Themes

### How do I change the Neovim colorscheme?

Run:

```bash
ivn-term-theme
```

This presents a list of available themes:

- flexoki-dark (default)
- tokyonight
- catppuccin
- gruvbox
- rose-pine
- nord
- kanagawa
- everforest
- nightfox
- onedark
- dracula
- solarized-osaka

Your selection is saved to `~/.config/ivn-term/nvim.theme`. Restart Neovim to apply.

The Neovim config reads this file at startup and sets the colorscheme accordingly (see `config/nvim/lua/plugins/colorscheme.lua`).

### How do I change the terminal color palette?

Edit `config/ghostty/config` in the repo (or `~/.config/ghostty/config` directly). The Ghostty config defines the ANSI color palette that most tools inherit.

This is the single source of truth for terminal colors. Changing the 16 ANSI values here changes the palette for tmux, starship, btop, lazygit, and everything else that uses ANSI named colors.

### What does ANSI passthrough mean in practice?

Most tools in this setup do not hard-code color values. They use ANSI named colors (`red`, `blue`, `brightblack`, etc.) and inherit the actual hex values from the terminal emulator. This means:

- **tmux** uses ANSI colors like `blue`, `black`, `default` -- no hex in its config.
- **starship** uses ANSI color names in its config.
- **btop** runs in TTY mode (`color_theme = "TTY"`, `force_tty = true`).
- **lazygit** uses defaults (ANSI).

Only Neovim has its own colorscheme plugin. Everything else follows the terminal.

To change the look of the entire setup, change the Ghostty palette and (optionally) the Neovim colorscheme. That is it.

---

## 6. SSH Setup

### How do I set up SSH key auth on a remote box?

Run:

```bash
ivn-term-ssh
```

This script:

1. Prompts you to paste your SSH public key (e.g., from `~/.ssh/id_ed25519.pub` on your local machine).
2. Adds it to `~/.ssh/authorized_keys` on the remote box (creates the file and directory with correct permissions if needed).
3. Optionally disables SSH password authentication by editing `/etc/ssh/sshd_config` and restarting sshd.

### Typical workflow

1. On your local machine, copy your public key: `cat ~/.ssh/id_ed25519.pub | pbcopy`
2. SSH into the remote box with password auth.
3. Run `ivn-term-ssh` and paste the key.
4. Confirm disabling password auth if you want to lock down the box.
5. Test SSH from another terminal before closing your current session.

---

## 7. Shell Customization

### Where are the config files?

All shell config lives under `config/shell/` in the repo (deployed to `~/.config/shell/`):

| File | Scope | Purpose |
|------|-------|---------|
| `aliases` | Shared (bash + zsh) | Shell aliases |
| `envs` | Shared | Environment variables |
| `functions` | Shared | Shell functions |
| `inits` | Shared | Eval statements (starship, zoxide, fzf, etc.) |
| `inputrc` | Bash only | Readline configuration |
| `zoptions` | Zsh only | Zsh setopt configuration |

The top-level `.bashrc` and `.zshrc` source all the shared files plus their shell-specific file.

### How do I add an alias?

Edit `config/shell/aliases` (or `~/.config/shell/aliases` directly):

```bash
alias k='kubectl'
alias dc='docker compose'
```

Then either open a new terminal or `source ~/.bashrc` / `source ~/.zshrc`.

### How do I add a function?

Edit `config/shell/functions`:

```bash
mkcd() {
  mkdir -p "$1" && cd "$1"
}
```

### How do I add an environment variable?

Edit `config/shell/envs`:

```bash
export EDITOR=nvim
export VISUAL=nvim
```

### How do I add an init (eval/source for a tool)?

Edit `config/shell/inits`:

```bash
eval "$(your-tool init bash)"   # or zsh — both share this file
```

### Shared vs shell-specific

Put everything in the shared files unless it genuinely only works in one shell. Bash-specific readline config goes in `inputrc`. Zsh-specific setopt calls go in `zoptions`. Everything else is shared.

### Committing changes back

If you edit files in `~/.config/shell/` directly, copy them back to the repo before committing:

```bash
cp ~/.config/shell/aliases ~/path-to-repo/config/shell/aliases
```

Or edit the repo files directly and run `ivn-term-refresh` to deploy.

---

## 8. Troubleshooting

### Homebrew not on PATH after install

Brew is installed but your current shell session does not see it. Run:

```bash
# Linux
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

# macOS (Apple Silicon)
eval "$(/opt/homebrew/bin/brew shellenv)"

# macOS (Intel)
eval "$(/usr/local/bin/brew shellenv)"
```

Then open a new terminal. The `.bashrc`/`.zshrc` should handle this going forward.

### mise not found

Check that `~/.local/bin` is in your PATH:

```bash
echo $PATH | tr ':' '\n' | grep local
```

If missing, add to `config/shell/envs`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

### Docker permission denied (Linux)

Your user is not in the docker group, or the group change has not taken effect:

```bash
sudo usermod -aG docker $(whoami)
```

Then log out and log back in (or reboot). A new terminal is not enough -- you need a full new login session.

### chsh fails

The shell binary must be listed in `/etc/shells`. Check:

```bash
cat /etc/shells
```

If your desired shell (e.g., `/home/linuxbrew/.linuxbrew/bin/zsh`) is missing:

```bash
echo /home/linuxbrew/.linuxbrew/bin/zsh | sudo tee -a /etc/shells
chsh -s /home/linuxbrew/.linuxbrew/bin/zsh
```

### Nerd Font glyphs not showing

Rebuild the font cache and restart your terminal:

```bash
fc-cache -fv
```

Make sure your terminal emulator is set to use "BlexMono Nerd Font" (or "BlexMono Nerd Font Mono"). If glyphs still do not render, verify the font is installed:

```bash
fc-list | grep -i blex
```

On macOS, the brew cask installs to the system font directory. No `fc-cache` needed, but a terminal restart is required.

### Neovim theme not changing after running ivn-term-theme

1. Verify the theme file was written:

```bash
cat ~/.config/ivn-term/nvim.theme
```

2. The file should contain exactly one line with the theme name (e.g., `tokyonight`).
3. Restart Neovim completely -- the theme is read at startup, not live-reloaded.
4. If the theme still does not apply, the colorscheme plugin for that theme may not be installed. Check `config/nvim/lua/plugins/colorscheme.lua` and add the plugin spec if missing.

### gum not found (bin scripts fail)

`ivn-term-refresh` and other bin scripts require gum for interactive prompts. Install it:

```bash
brew install gum
```

---

## 9. Bin Scripts Reference

All scripts are installed to `~/.local/bin/` and use gum for interactive prompts.

| Script | Purpose | Usage |
|--------|---------|-------|
| `ivn-term-refresh` | Pull latest repo changes and re-run the full installer. Overwrites configs. | `ivn-term-refresh` |
| `ivn-term-setup` | First-boot wizard: git identity, GitHub CLI auth, Tailscale connection. Saves a marker to `~/.config/ivn-term/.setup-done` so it only runs once (delete the marker to re-run). | `ivn-term-setup` |
| `ivn-term-ssh` | Add an SSH public key to `~/.ssh/authorized_keys`. Optionally disable password auth and restart sshd. | `ivn-term-ssh` |
| `ivn-term-theme` | Switch the Neovim colorscheme. Saves selection to `~/.config/ivn-term/nvim.theme`. Default: flexoki-dark. | `ivn-term-theme` |

All four scripts are interactive. They prompt before making changes and can be re-run safely.
