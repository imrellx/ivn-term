---
id: UR-001
title: "Implement ivn-term from package-strategy.md"
created_at: 2026-03-27T00:00:00Z
requests: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
word_count: 2800
---

## Summary

Implement the full ivn-term terminal bootstrap system as specified in `plans/package-strategy.md`. This covers the installer orchestrator, native/brew/mise package scripts, font installation, shell configuration, tool configs with flexoki-dark theme, and bin utility scripts.

## Verbatim Input

User invoked: `do work run @plans/package-strategy.md`

The full source document is at `plans/package-strategy.md` (327 lines). It specifies:

- Four-tier package strategy: native, Homebrew, mise, config-only
- Three primary platforms (Arch, Debian, Fedora) + macOS secondary
- Repo structure with install/, config/, bin/ directories
- 10-step install flow from platform detection through interactive setup
- Native packages (~15) for each distro
- Homebrew packages (~30) across shell, editors, monitoring, dev tools, network
- mise runtimes (Node, Bun, Python, Rust, Go, Zig, Ruby, Swift) + 6 AI tools
- Shell config architecture: shared layer (aliases, envs, functions, inits) + shell-specific (inputrc, zoptions)
- Flexoki-dark theme across 10 tools
- 4 bin scripts: refresh, setup, ssh, theme
- Config-only tier for ghostty
