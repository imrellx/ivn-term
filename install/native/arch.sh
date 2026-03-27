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
sudo pacman -Syy --noconfirm

echo "==> Installing native packages via pacman..."
sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"

# --- Post-install: Docker ---
echo "==> Enabling and starting Docker..."
sudo systemctl enable --now docker

echo "==> Adding $USER to docker group..."
sudo usermod -aG docker "$USER"

echo ""
echo "Done. Log out and back in for docker group membership to take effect."
