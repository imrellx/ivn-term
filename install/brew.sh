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
  tealdeer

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

failed_packages=()

for pkg in "${PACKAGES[@]}"; do
  echo "-> brew install $pkg"
  if ! brew install "$pkg" 2>&1; then
    echo "WARNING: $pkg install failed — skipping"
    failed_packages+=("$pkg")
  fi
done

if [[ ${#failed_packages[@]} -gt 0 ]]; then
  echo ""
  echo "WARNING: The following packages failed to install:"
  for pkg in "${failed_packages[@]}"; do
    echo "  - $pkg"
  done
  echo "These can be retried later with: brew install <package>"
fi

echo "Homebrew packages done."
