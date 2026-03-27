#!/usr/bin/env bash
set -euo pipefail

# ivn-term installer
# Detects platform, installs packages across four tiers (native/brew/mise/config-only),
# deploys configs and bin scripts, sets default shell.

# ---------------------------------------------------------------------------
# Output helpers — raw ANSI (tput may not exist on bare systems)
# All output goes to stderr so piped installs stay clean.
# ---------------------------------------------------------------------------

_red='\033[0;31m'
_green='\033[0;32m'
_yellow='\033[0;33m'
_blue='\033[0;34m'
_bold='\033[1m'
_reset='\033[0m'

info()    { printf "${_blue}[info]${_reset}  %s\n" "$*" >&2; }
success() { printf "${_green}[ok]${_reset}    %s\n" "$*" >&2; }
warn()    { printf "${_yellow}[warn]${_reset}  %s\n" "$*" >&2; }
error()   { printf "${_red}[error]${_reset} %s\n" "$*" >&2; }
step()    { printf "\n${_bold}==> %s${_reset}\n" "$*" >&2; }

# ---------------------------------------------------------------------------
# ERR trap — step-level failure reporting
# ---------------------------------------------------------------------------

CURRENT_STEP=""
CURRENT_HINT=""

on_error() {
  if [[ -n "$CURRENT_STEP" ]]; then
    error "Failed during: $CURRENT_STEP"
    if [[ -n "$CURRENT_HINT" ]]; then
      error "$CURRENT_HINT"
    fi
  fi
}
trap on_error ERR

# ---------------------------------------------------------------------------
# Utility
# ---------------------------------------------------------------------------

command_exists() { command -v "$1" &>/dev/null; }

# ---------------------------------------------------------------------------
# detect_platform — sets PLATFORM (linux/macos) and DISTRO (arch/debian/fedora/macos)
# ---------------------------------------------------------------------------

detect_platform() {
  local kernel
  kernel="$(uname -s)"

  case "$kernel" in
    Linux)
      PLATFORM="linux"
      if [[ -f /etc/os-release ]]; then
        # shellcheck source=/dev/null
        source /etc/os-release
        local id="${ID:-}"
        local id_like="${ID_LIKE:-}"

        if [[ "$id" == "arch" || "$id_like" == *"arch"* ]]; then
          DISTRO="arch"
        elif [[ "$id" == "debian" || "$id" == "ubuntu" || "$id_like" == *"debian"* ]]; then
          DISTRO="debian"
        elif [[ "$id" == "fedora" || "$id" == "rhel" || "$id" == "centos" || "$id_like" == *"fedora"* || "$id_like" == *"rhel"* ]]; then
          DISTRO="fedora"
        else
          error "Unsupported Linux distro: ${id} (ID_LIKE: ${id_like})"
          error "Supported: arch, debian/ubuntu, fedora/rhel"
          exit 1
        fi
      else
        error "Cannot detect Linux distro — /etc/os-release not found"
        exit 1
      fi
      ;;
    Darwin)
      PLATFORM="macos"
      DISTRO="macos"
      ;;
    *)
      error "Unsupported platform: $kernel"
      exit 1
      ;;
  esac

  export PLATFORM DISTRO
}

# ---------------------------------------------------------------------------
# resolve_repo_dir — sets IVN_TERM_DIR to the repo root
# ---------------------------------------------------------------------------

resolve_repo_dir() {
  # 1. Explicit env override
  if [[ -n "${IVN_TERM_DIR:-}" ]]; then
    info "Using IVN_TERM_DIR from environment: $IVN_TERM_DIR"
    export IVN_TERM_DIR
    return
  fi

  # 2. Running from a cloned repo (BASH_SOURCE resolves)
  local script_dir
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  if [[ -d "$script_dir/install" || -d "$script_dir/config" || -f "$script_dir/CLAUDE.md" ]]; then
    IVN_TERM_DIR="$script_dir"
    info "Running from repo: $IVN_TERM_DIR"
    export IVN_TERM_DIR
    return
  fi

  # 3. curl-pipe: clone (or pull) to ~/.ivn-term
  local clone_target="$HOME/.ivn-term"
  if [[ -d "$clone_target/.git" ]]; then
    info "Updating existing clone at $clone_target"
    git -C "$clone_target" pull --ff-only || warn "git pull failed — using existing checkout"
  else
    info "Cloning ivn-term to $clone_target"
    git clone https://github.com/YOUR_USER/ivn-term.git "$clone_target"
  fi
  IVN_TERM_DIR="$clone_target"
  export IVN_TERM_DIR
}

# ---------------------------------------------------------------------------
# ensure_git — install git via system package manager on bare systems
# ---------------------------------------------------------------------------

ensure_git() {
  command_exists git && return

  warn "git not found — installing via system package manager"

  if command_exists apt-get; then
    sudo apt-get update -qq && sudo apt-get install -y -qq git
  elif command_exists pacman; then
    sudo pacman -Sy --noconfirm git
  elif command_exists dnf; then
    sudo dnf install -y -q git
  elif command_exists brew; then
    brew install git
  else
    error "Cannot install git — no known package manager found"
    exit 1
  fi

  success "git installed"
}

# ---------------------------------------------------------------------------
# Root check
# ---------------------------------------------------------------------------

check_not_root() {
  if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
    error "Do not run this installer as root."
    error "Homebrew refuses to run as root, and user-level configs would end up in /root."
    error "Run as your normal user — the script will use sudo where needed."
    exit 1
  fi
}

# ---------------------------------------------------------------------------
# Step functions
# ---------------------------------------------------------------------------

step_01_detect_platform() {
  CURRENT_STEP="Step 1/11 — Detecting platform"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  step "Step 1/11 — Detecting platform"
  detect_platform
  success "Platform: $PLATFORM | Distro: $DISTRO"
}

step_02_native_packages() {
  CURRENT_STEP="Step 2/11 — Native packages"
  CURRENT_HINT="You can re-run this step with: bash $IVN_TERM_DIR/install/native/${DISTRO}.sh"
  step "Step 2/11 — Native packages"
  if [[ "$PLATFORM" == "macos" ]]; then
    info "Skipping native packages on macOS (brew handles everything)"
    return
  fi

  local script="$IVN_TERM_DIR/install/native/${DISTRO}.sh"
  if [[ -f "$script" ]]; then
    info "Running $script"
    bash "$script"
    success "Native packages installed"
  else
    warn "Native script not found: $script — skipping"
  fi
}

step_03_install_homebrew() {
  CURRENT_STEP="Step 3/11 — Homebrew"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  step "Step 3/11 — Homebrew"
  if command_exists brew; then
    success "Homebrew already installed"
    return
  fi

  info "Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  # Make brew available in this session
  if [[ "$PLATFORM" == "linux" ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  elif [[ "$PLATFORM" == "macos" ]]; then
    if [[ -f /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -f /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi

  success "Homebrew installed"
}

step_04_brew_packages() {
  CURRENT_STEP="Step 4/11 — Brew packages"
  CURRENT_HINT="You can re-run this step with: bash $IVN_TERM_DIR/install/brew.sh"
  step "Step 4/11 — Brew packages"
  local script="$IVN_TERM_DIR/install/brew.sh"
  if [[ -f "$script" ]]; then
    info "Running $script"
    bash "$script"
    success "Brew packages installed"
  else
    warn "Brew script not found: $script — skipping"
  fi
}

step_05_install_mise() {
  CURRENT_STEP="Step 5/11 — mise"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  step "Step 5/11 — mise"
  if command_exists mise; then
    success "mise already installed"
    return
  fi

  info "Installing mise..."
  curl -fsSL https://mise.run | sh

  # Make mise available in this session
  export MISE_YES=1
  if [[ -f "$HOME/.local/bin/mise" ]]; then
    eval "$("$HOME/.local/bin/mise" activate bash)"
  fi

  success "mise installed"
}

step_06_mise_runtimes() {
  CURRENT_STEP="Step 6/11 — mise runtimes"
  CURRENT_HINT="You can re-run this step with: bash $IVN_TERM_DIR/install/mise.sh"
  step "Step 6/11 — mise runtimes"
  local script="$IVN_TERM_DIR/install/mise.sh"
  if [[ -f "$script" ]]; then
    info "Running $script"
    bash "$script"
    success "mise runtimes installed"
  else
    warn "mise script not found: $script — skipping"
  fi
}

step_07_nerd_font() {
  CURRENT_STEP="Step 7/11 — Nerd Font"
  CURRENT_HINT="You can re-run this step with: bash $IVN_TERM_DIR/install/font.sh"
  step "Step 7/11 — Nerd Font"
  local script="$IVN_TERM_DIR/install/font.sh"
  if [[ -f "$script" ]]; then
    info "Running $script"
    bash "$script"
    success "Nerd Font installed"
  else
    warn "Font script not found: $script — skipping"
  fi
}

step_08_deploy_configs() {
  CURRENT_STEP="Step 8/11 — Deploy configs"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  step "Step 8/11 — Deploy configs"
  local config_src="$IVN_TERM_DIR/config"

  if [[ ! -d "$config_src" ]]; then
    warn "Config directory not found: $config_src — skipping"
    return
  fi

  # Deploy config/ into ~/.config/
  mkdir -p "$HOME/.config"
  if ! rsync -a "$config_src/" "$HOME/.config/"; then
    error "Failed to deploy configs — check permissions on ~/.config/"
    return 1
  fi
  success "Configs deployed to ~/.config/"

  # Deploy .bashrc and .zshrc with backup
  local ivn_marker="# managed by ivn-term"

  for rcfile in .bashrc .zshrc; do
    local src="$IVN_TERM_DIR/$rcfile"
    local dest="$HOME/$rcfile"

    if [[ ! -f "$src" ]]; then
      continue
    fi

    # Back up existing file if it exists and isn't already ours
    if [[ -f "$dest" ]] && ! grep -q "$ivn_marker" "$dest" 2>/dev/null; then
      local backup="${dest}.pre-ivn-term"
      info "Backing up $dest to $backup"
      cp "$dest" "$backup"
    fi

    cp "$src" "$dest"
    info "Deployed $rcfile"
  done

  success "Shell configs deployed"
}

step_09_deploy_bin() {
  CURRENT_STEP="Step 9/11 — Deploy bin scripts"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  step "Step 9/11 — Deploy bin scripts"
  local bin_src="$IVN_TERM_DIR/bin"

  if [[ ! -d "$bin_src" ]]; then
    warn "bin/ directory not found: $bin_src — skipping"
    return
  fi

  local bin_dest="$HOME/.local/bin"
  mkdir -p "$bin_dest"

  for script in "$bin_src"/*; do
    [[ -f "$script" ]] || continue
    if ! cp "$script" "$bin_dest/"; then
      warn "Failed to deploy $(basename "$script")"
      continue
    fi
    chmod +x "$bin_dest/$(basename "$script")"
  done

  success "Bin scripts deployed to $bin_dest"
}

step_10_shell_choice() {
  CURRENT_STEP="Step 10/11 — Default shell"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  step "Step 10/11 — Default shell"

  local current_shell
  current_shell="$(basename "${SHELL:-/bin/bash}")"

  local choice
  # Non-interactive override (for automated testing)
  if [[ -n "${IVN_SHELL_CHOICE:-}" ]]; then
    choice="$IVN_SHELL_CHOICE"
    info "Using IVN_SHELL_CHOICE=$choice"
  elif command_exists gum; then
    info "Select your default login shell:"
    choice="$(gum choose bash zsh)" || choice=""
  elif [[ -t 0 ]]; then
    printf "Default shell — (b)ash or (z)sh? [current: %s]: " "$current_shell" >&2
    read -r answer
    case "$answer" in
      z|zsh) choice="zsh" ;;
      b|bash|"") choice="bash" ;;
      *) choice="bash" ;;
    esac
  else
    info "Non-interactive mode — keeping current shell ($current_shell)"
    return
  fi

  if [[ -z "$choice" ]]; then
    info "No selection — keeping current shell ($current_shell)"
    return
  fi

  # Find the shell binary
  local shell_bin
  shell_bin="$(command -v "$choice" 2>/dev/null || true)"

  if [[ -z "$shell_bin" ]]; then
    warn "$choice not found in PATH — skipping shell change"
    return
  fi

  # Ensure the shell is in /etc/shells
  if ! grep -qxF "$shell_bin" /etc/shells 2>/dev/null; then
    info "Adding $shell_bin to /etc/shells"
    echo "$shell_bin" | sudo tee -a /etc/shells >/dev/null
  fi

  # Change default shell if different
  if [[ "$(basename "$SHELL")" != "$choice" ]]; then
    info "Changing default shell to $shell_bin"
    sudo chsh -s "$shell_bin" "$(whoami)"
    success "Default shell set to $choice (takes effect on next login)"
  else
    success "Already using $choice"
  fi
}

step_11_interactive_setup() {
  CURRENT_STEP="Step 11/11 — Interactive setup"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  step "Step 11/11 — Interactive setup"

  # Non-interactive override (for automated testing)
  if [[ "${IVN_SKIP_SETUP:-}" == "1" ]]; then
    info "IVN_SKIP_SETUP=1 — skipping interactive setup"
    return
  fi

  local setup_bin="$HOME/.local/bin/ivn-term-setup"

  if [[ ! -x "$setup_bin" ]]; then
    info "ivn-term-setup not found — skipping interactive setup"
    return
  fi

  local run_setup
  if command_exists gum; then
    if gum confirm "Run first-boot setup? (git identity, gh auth, tailscale)"; then
      run_setup=true
    else
      run_setup=false
    fi
  elif [[ -t 0 ]]; then
    printf "Run first-boot setup? (git identity, gh auth, tailscale) [y/N]: " >&2
    read -r answer
    case "$answer" in
      y|Y|yes) run_setup=true ;;
      *) run_setup=false ;;
    esac
  else
    info "Non-interactive mode — skipping setup"
    return
  fi

  if [[ "$run_setup" == true ]]; then
    "$setup_bin"
  else
    info "Skipped — run ivn-term-setup later to configure git, gh, tailscale"
  fi
}

# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------

main() {
  printf "\n${_bold}ivn-term${_reset} — terminal bootstrap\n\n" >&2

  # Auto-trust mise config files (needed for VMs with shared filesystems)
  export MISE_YES=1

  CURRENT_STEP="Pre-flight — root check"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  check_not_root

  CURRENT_STEP="Pre-flight — ensuring git"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  ensure_git

  CURRENT_STEP="Pre-flight — resolving repo directory"
  CURRENT_HINT="Re-run the full installer — completed steps will be skipped."
  resolve_repo_dir

  step_01_detect_platform
  step_02_native_packages
  step_03_install_homebrew
  step_04_brew_packages
  step_05_install_mise
  step_06_mise_runtimes
  step_07_nerd_font
  step_08_deploy_configs
  step_09_deploy_bin
  step_10_shell_choice
  step_11_interactive_setup

  printf "\n${_green}${_bold}Done!${_reset} ${_green}Open a new terminal session to pick up all changes.${_reset}\n" >&2
}

main "$@"
