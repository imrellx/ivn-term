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
  rsync
  unzip
  zsh
  fontconfig
)

echo "==> Installing development tools..."
sudo dnf install -y gcc gcc-c++ make automake autoconf

echo "==> Installing native packages via dnf..."
sudo dnf install -y "${PACKAGES[@]}"

# --- Docker CE (requires external repo on Fedora) ---
echo "==> Adding Docker CE repository..."
sudo dnf -y install dnf-plugins-core
# DNF5 (Fedora 41+) uses different syntax for adding repos
if dnf config-manager addrepo --help &>/dev/null 2>&1; then
  sudo dnf config-manager addrepo --overwrite --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo
else
  sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo
fi

echo "==> Installing Docker CE..."
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# --- Post-install: Docker ---
echo "==> Enabling and starting Docker..."
sudo systemctl enable --now docker

echo "==> Adding $USER to docker group..."
sudo usermod -aG docker "$USER"

echo ""
echo "Done. Log out and back in for docker group membership to take effect."
