#!/usr/bin/env bash
set -euo pipefail

# ivn-term — Fedora native packages
# Installs only system-level packages that genuinely need distro integration.

PACKAGES=(
  git
  sudo
  openssh-server
  less
  man-db
  curl
  wget
  gnupg2
  net-tools
  whois
  openssl-devel
  libyaml-devel
  kitty-terminfo
)

echo "==> Installing development tools group..."
sudo dnf group install -y "Development Tools"

echo "==> Installing native packages via dnf..."
sudo dnf install -y "${PACKAGES[@]}"

# --- Docker CE (requires external repo on Fedora) ---
echo "==> Adding Docker CE repository..."
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo

echo "==> Installing Docker CE..."
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# --- Post-install: Docker ---
echo "==> Enabling and starting Docker..."
sudo systemctl enable --now docker

echo "==> Adding $USER to docker group..."
sudo usermod -aG docker "$USER"

echo ""
echo "Done. Log out and back in for docker group membership to take effect."
