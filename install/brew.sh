#!/usr/bin/env bash
set -euo pipefail

# Homebrew package install — one list, all platforms.
# Idempotent: brew install skips already-installed packages.

if ! command -v brew &>/dev/null; then
  echo "ERROR: brew not found. Install Homebrew first." >&2
  exit 1
fi

# Platform detection: prefer PLATFORM env var, fallback to uname.
if [[ -z "${PLATFORM:-}" ]]; then
  case "$(uname -s)" in
    Darwin) PLATFORM="macos" ;;
    *)      PLATFORM="linux" ;;
  esac
fi
case "$PLATFORM" in
  macos) IS_MACOS=true ;;
  *)            IS_MACOS=false ;;
esac

PACKAGES=(
  # Shell & terminal
  zsh
  starship
  fzf
  eza
  zoxide
  tmux
  sesh

  # File managers
  yazi
  superfile

  # Editors
  neovim
  vim
  helix

  # System monitoring & utilities
  btop
  jq
  gum
  tldr

  # Development tools
  lazygit
  lazydocker
  gh
  luarocks
  llvm          # provides clang

  # Language companion tools
  uv
  ruff
  ty
  zig

  # Network
  tailscale
)

echo "Installing Homebrew packages..."
brew install "${PACKAGES[@]}"

echo "Homebrew packages installed."
