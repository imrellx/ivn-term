# Decisions

A running log of project decisions — what changed and why.

| Date | What Changed | Why |
|------|-------------|-----|
| 2026-03-27 | Four-tier package model: native / brew / mise / config-only | Native for OS-level (build tools, docker, system libs). Brew for standalone CLI binaries (same binary everywhere). Mise for runtimes + runtime-dependent tools. Config-only for tools where config ships but binary install is manual. Eliminates distro-specific install paths for ~20 packages. |
| 2026-03-27 | Single repo (not split like DHH's omaterm/omadots) | Installer is simple enough with the brew/mise approach. One place to maintain. Configs live next to the install logic that deploys them. |
| 2026-03-27 | Bash + zsh, no fish | Both shells configured with shared config layer (aliases, envs, functions, inits). Fish dropped — POSIX-incompatible syntax means double maintenance for no real gain. |
| 2026-03-27 | Flexoki-dark as universal theme | Baked into all configs. No theme picker on install — just works. Optional theme-switch script kept for experimentation. |
| 2026-03-27 | Node 22+ as runtime floor | codex-cli requires it. All other AI tools work with 18-20+, so 22 covers everything. |
| 2026-03-27 | Ghostty — config only, no binary | Config ships in repo. Binary installed manually per environment. Avoids platform install mess. |
| 2026-03-27 | BlexMono Nerd Font | macOS: brew cask. Linux: manual download + fc-cache. Required by superfile, yazi, starship glyphs. |
