#!/usr/bin/env bash
set -euo pipefail

# mise runtimes and AI tools install script
# Installs language runtimes and npm-based AI/coding tools globally via mise.

if ! command -v mise &>/dev/null; then
  echo "Error: mise is not installed or not in PATH" >&2
  exit 1
fi

# --- Language runtimes ---
runtimes=(
  "node@22"
  "bun@latest"
  "python@latest"
  "rust@latest"
  "go@latest"
  "zig@latest"
  "ruby@latest"
  "swift@latest"  # lower priority — may not work well on all Linux
)

for rt in "${runtimes[@]}"; do
  echo "-> mise use -g $rt"
  mise use -g "$rt"
done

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
  mise use -g "$tool"
done

# --- Install everything registered above ---
echo "-> mise install (ensuring all versions are downloaded)"
mise install

echo "mise setup complete."
