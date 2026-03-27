#!/usr/bin/env bash
set -euo pipefail

# Nerd Font installer — BlexMono (IBM Plex Mono)
# Uses PLATFORM env var from install.sh, falls back to uname detection.

if [[ -z "${PLATFORM:-}" ]]; then
  case "$(uname -s)" in
    Darwin) PLATFORM="macos" ;;
    Linux)  PLATFORM="linux" ;;
    *)      PLATFORM="$(uname -s)" ;;
  esac
fi

case "$PLATFORM" in
  macos)
    echo "Installing BlexMono Nerd Font via Homebrew..."
    brew install --cask font-blex-mono-nerd-font
    ;;
  linux)
    if fc-list | grep -qi "BlexMono"; then
      echo "BlexMono Nerd Font already installed, skipping."
      exit 0
    fi

    FONT_DIR="$HOME/.local/share/fonts"
    ZIP_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/IBMPlexMono.zip"
    TMP_ZIP="$(mktemp /tmp/IBMPlexMono-XXXXXX.zip)"

    echo "Downloading BlexMono Nerd Font..."
    if ! curl -fsSL -o "$TMP_ZIP" "$ZIP_URL"; then
      echo "WARNING: Failed to download Nerd Font — URL may be unreachable: $ZIP_URL" >&2
      rm -f "$TMP_ZIP"
      exit 0
    fi

    mkdir -p "$FONT_DIR"

    echo "Extracting to $FONT_DIR..."
    if ! unzip -o -q "$TMP_ZIP" -d "$FONT_DIR"; then
      echo "WARNING: Failed to extract Nerd Font — zip may be corrupt or incomplete" >&2
      rm -f "$TMP_ZIP"
      exit 0
    fi

    rm -f "$TMP_ZIP"

    echo "Rebuilding font cache..."
    if ! fc-cache -fv; then
      echo "WARNING: fc-cache failed — font is installed but cache will rebuild on next login" >&2
    fi

    echo "BlexMono Nerd Font installed."
    ;;
  *)
    echo "Unsupported platform: $PLATFORM" >&2
    exit 1
    ;;
esac
