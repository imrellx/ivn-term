#!/usr/bin/env bash
set -euo pipefail

# ivn-term — Arch Linux native packages
# Installs only system-level packages that genuinely need distro integration.

PACKAGES=(
  base-devel
  git
  sudo
  openssh
  docker
  docker-buildx
  docker-compose
  less
  man-db
  curl
  wget
  gnupg
  inetutils
  whois
  openssl
  libyaml
  kitty-terminfo
  rsync
  unzip
  zsh
  fontconfig
)

echo "==> Refreshing package database..."
if ! sudo pacman -Syy --noconfirm; then
  echo "ERROR: Failed to refresh package database. Re-run manually:" >&2
  echo "  sudo pacman -Syy --noconfirm" >&2
  exit 1
fi

echo "==> Installing native packages via pacman..."
if ! sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"; then
  echo "ERROR: Package install failed. Re-run manually:" >&2
  echo "  sudo pacman -S --needed --noconfirm ${PACKAGES[*]}" >&2
  exit 1
fi

# --- Post-install: Docker ---
echo "==> Enabling and starting Docker..."
if ! sudo systemctl enable --now docker; then
  echo "WARNING: Failed to enable Docker — run: sudo systemctl enable --now docker" >&2
fi

echo "==> Adding $USER to docker group..."
if ! sudo usermod -aG docker "$USER"; then
  echo "WARNING: Failed to add $USER to docker group — run: sudo usermod -aG docker \$USER" >&2
fi

echo ""
echo "Done. Log out and back in for docker group membership to take effect."
