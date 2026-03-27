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
if ! sudo dnf install -y gcc gcc-c++ make automake autoconf; then
  echo "ERROR: Dev tools install failed. Re-run manually:" >&2
  echo "  sudo dnf install -y gcc gcc-c++ make automake autoconf" >&2
  exit 1
fi

echo "==> Installing native packages via dnf..."
if ! sudo dnf install -y "${PACKAGES[@]}"; then
  echo "ERROR: Package install failed. Re-run manually:" >&2
  echo "  sudo dnf install -y ${PACKAGES[*]}" >&2
  exit 1
fi

# --- Docker CE (requires external repo on Fedora) ---
docker_repo_ok=true
echo "==> Adding Docker CE repository..."
if ! sudo dnf -y install dnf-plugins-core; then
  echo "WARNING: Failed to install dnf-plugins-core" >&2
  docker_repo_ok=false
fi

if [[ "$docker_repo_ok" == true ]]; then
  # DNF5 (Fedora 41+) uses different syntax for adding repos
  if dnf config-manager addrepo --help &>/dev/null 2>&1; then
    if ! sudo dnf config-manager addrepo --overwrite --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo; then
      echo "WARNING: Failed to add Docker CE repo — see https://docs.docker.com/engine/install/fedora/" >&2
      docker_repo_ok=false
    fi
  else
    if ! sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo; then
      echo "WARNING: Failed to add Docker CE repo — see https://docs.docker.com/engine/install/fedora/" >&2
      docker_repo_ok=false
    fi
  fi
fi

if [[ "$docker_repo_ok" == true ]]; then
  echo "==> Installing Docker CE..."
  if ! sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin; then
    echo "WARNING: Docker CE install failed — see https://docs.docker.com/engine/install/fedora/" >&2
  fi
else
  echo "WARNING: Skipping Docker CE install — repo addition failed" >&2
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
