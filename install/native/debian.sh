#!/usr/bin/env bash
set -euo pipefail

# ivn-term — Debian/Ubuntu native packages
# Installs only system-level packages that genuinely need distro integration.

PACKAGES=(
  build-essential
  git
  sudo
  openssh-server
  docker.io
  docker-buildx
  docker-compose-v2
  less
  man-db
  curl
  wget
  gnupg
  net-tools
  whois
  libssl-dev
  libyaml-dev
  kitty-terminfo
  rsync
  unzip
  zsh
  fontconfig
)

echo "==> Updating package index..."
sudo apt-get update

echo "==> Installing native packages via apt-get..."
sudo apt-get install -y "${PACKAGES[@]}"

# --- Post-install: Docker ---
echo "==> Enabling and starting Docker..."
sudo systemctl enable --now docker

echo "==> Adding $USER to docker group..."
sudo usermod -aG docker "$USER"

echo ""
echo "Done. Log out and back in for docker group membership to take effect."
