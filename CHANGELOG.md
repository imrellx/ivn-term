# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Changed
- Removed `zig` from brew.sh — already managed by mise as a runtime, was duplicated in both
- Removed `zsh` from brew.sh — already installed via native packages on Linux, built-in on macOS
- Updated package-strategy.md: resolved Zig TBD (→ mise), zsh placement (→ native)

### Added
- Main `install.sh` orchestrator — platform detection, 11-step install flow, curl-pipe support
- Native package scripts for Arch, Debian, and Fedora (`install/native/`)
- Homebrew install script with 26 formulae (`install/brew.sh`)
- mise install script for 8 runtimes + 6 AI/coding tools (`install/mise.sh`)
- Nerd Font installer for BlexMono — brew cask on macOS, manual on Linux (`install/font.sh`)
- Shell config layer — shared aliases, envs, functions, inits for bash + zsh
- Tool configs with ANSI passthrough theming (tmux, starship, btop, lazygit, yazi)
- Neovim config — LazyVim + flexoki-dark colorscheme + transparency plugin
- Ghostty config (config-only) — flexoki-dark ANSI palette definition
- Configs for helix, vim, git, mise, sesh, superfile, opencode
- Bin utility scripts: ivn-term-refresh, ivn-term-setup, ivn-term-ssh, ivn-term-theme

### Fixed
- Non-interactive install support: `IVN_SHELL_CHOICE` and `IVN_SKIP_SETUP` env vars, TTY detection fallbacks
- Missing native packages: rsync, unzip, zsh, fontconfig added to all distro scripts
- Fedora: replaced "Development Tools" group install with individual packages (gcc, g++, make)
- Fedora: DNF5 docker repo syntax (`addrepo --overwrite --from-repofile=`)
- Arch: stale package database — forced refresh before install
- mise: resilient runtime installs — individual failures no longer kill the script
- mise: auto-trust config files for shared filesystem environments (`MISE_YES=1`)
