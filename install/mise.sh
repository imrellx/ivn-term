#!/usr/bin/env bash
set -euo pipefail

# mise runtimes and AI tools install script
# Installs language runtimes and npm-based AI/coding tools globally via mise.

if ! command -v mise &>/dev/null; then
  echo "Error: mise is not installed or not in PATH" >&2
  exit 1
fi

# Auto-trust config files (needed when running in VMs with shared filesystems)
export MISE_YES=1
# Explicitly trust any config files mise might find in shared filesystem paths
for cfg in /Users/*/.[cC]onfig/mise/config.toml "$HOME/.config/mise/config.toml"; do
  [[ -f "$cfg" ]] && mise trust "$cfg" 2>/dev/null || true
done

# --- Language runtimes ---
runtimes=(
  "node@22"
  "bun@latest"
  "python@latest"
  "rust@latest"
  "go@latest"
  "zig@latest"
  "ruby@latest"
)

failed_items=()

for rt in "${runtimes[@]}"; do
  echo "-> mise use -g $rt"
  if ! mise use -g "$rt" 2>&1; then
    echo "WARNING: $rt install failed — skipping"
    failed_items+=("$rt")
  fi
done

# Swift — best-effort, may not work on all platforms (especially ARM Linux)
echo "-> mise use -g swift@latest (best-effort)"
if ! mise use -g "swift@latest" 2>&1; then
  echo "WARNING: swift install failed (expected on some platforms) — skipping"
  failed_items+=("swift@latest")
fi

# --- AI / coding tools (npm) ---
ai_tools=(
  "npm:@anthropic-ai/claude-code"
  "npm:@openai/codex"
  "npm:@google/gemini-cli"
  "npm:opencode-ai"
  "npm:@mariozechner/pi-coding-agent"
  "npm:@oh-my-pi/pi-coding-agent"
)

for tool in "${ai_tools[@]}"; do
  echo "-> mise use -g $tool"
  if ! mise use -g "$tool" 2>&1; then
    echo "WARNING: $tool install failed — skipping"
    failed_items+=("$tool")
  fi
done

# --- Install everything registered above ---
echo "-> mise install (ensuring all versions are downloaded)"
mise install || true

if [[ ${#failed_items[@]} -gt 0 ]]; then
  echo ""
  echo "WARNING: The following items failed to install:"
  for item in "${failed_items[@]}"; do
    echo "  - $item"
  done
  echo "These can be retried later with: mise use -g <tool>"
fi

echo "mise setup complete."
