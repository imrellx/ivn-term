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
if ! sudo apt-get update; then
  echo "ERROR: Failed to update package index. Re-run manually:" >&2
  echo "  sudo apt-get update" >&2
  exit 1
fi

echo "==> Installing native packages via apt-get..."
if ! sudo apt-get install -y "${PACKAGES[@]}"; then
  echo "ERROR: Package install failed. Re-run manually:" >&2
  echo "  sudo apt-get install -y ${PACKAGES[*]}" >&2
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
