---
id: REQ-002
title: "Native package scripts (arch, debian, fedora)"
status: completed
claimed_at: 2026-03-27T00:00:00Z
completed_at: 2026-03-27T00:00:00Z
route: B
created_at: 2026-03-27T00:00:00Z
user_request: UR-001
batch: ivn-term-bootstrap
---

# Native package scripts (arch, debian, fedora)

## What

Create three scripts — `install/native/arch.sh`, `install/native/debian.sh`, `install/native/fedora.sh` — each installing only system-level packages that genuinely need distro integration.

## Detailed Requirements

### Package list (all three distros, equivalent packages):

| Package | Why native |
|---------|-----------|
| base-devel / build-essential / @development-tools | Compiler toolchain, system-level |
| git | Foundation, needed before anything else runs |
| sudo | System privilege management |
| openssh-server | System service, needs sshd integration |
| docker (+buildx, compose) | Kernel modules, cgroups, systemd service |
| less | Core pager, often a dependency of other system packages |
| man-db | System man page infrastructure |
| curl, wget, gpg | Bootstrap dependencies — needed to install brew/mise |
| inetutils / net-tools | System networking utilities |
| whois | System networking |
| libssl-dev | System library, build dependency |
| libyaml | System library, Ruby build dependency |
| kitty-terminfo | Terminal info, distro-specific paths |

### Per-distro details:

- **arch.sh**: Use `pacman -S --needed --noconfirm`. Package names: `base-devel`, `openssh`, `docker`, `docker-buildx`, `docker-compose`, etc.
- **debian.sh**: Use `apt-get install -y`. Package names: `build-essential`, `openssh-server`, `docker.io` or Docker CE repo, `libssl-dev`, `libyaml-dev`, etc.
- **fedora.sh**: Use `dnf install -y`. Group: `@development-tools`. Package names: `openssh-server`, `docker-ce` (from repo), `openssl-devel`, `libyaml-devel`, etc.

### Post-install:

- Enable and start Docker service (`systemctl enable --now docker`)
- Add current user to docker group

## Constraints

- ~15 packages per distro — keep it minimal
- Only things that genuinely need distro integration
- Scripts run with sudo/root

## Builder Guidance

**Certainty: Firm** — package list is explicit. Map each package to the correct distro-specific name. Docker setup may need repo configuration on Debian/Fedora.

## Full Context

See plans/package-strategy.md § "Native (pacman / apt / dnf)"

## Verification

- **Source reference**: plans/package-strategy.md § "Native (pacman / apt / dnf)"
- **Pre-fix coverage**: 100% (19/19 items covered)
- **Post-fix coverage**: 100% (19/19 items covered)

| # | Item | Status |
|---|------|--------|
| 1 | base-devel / build-essential / @development-tools | Full |
| 2 | git | Full |
| 3 | sudo | Full |
| 4 | openssh-server | Full |
| 5 | docker (+buildx, compose) | Full |
| 6 | less | Full |
| 7 | man-db | Full |
| 8 | curl, wget, gpg | Full |
| 9 | inetutils / net-tools | Full |
| 10 | whois | Full |
| 11 | libssl-dev | Full |
| 12 | libyaml | Full |
| 13 | kitty-terminfo | Full |
| 14 | arch.sh with pacman -S --needed --noconfirm | Full |
| 15 | debian.sh with apt-get install -y | Full |
| 16 | fedora.sh with dnf install -y | Full |
| 17 | Post-install: enable/start Docker service | Full |
| 18 | Post-install: add user to docker group | Full |
| 19 | ~15 packages per distro constraint | Full |

## Triage
**Route: B** — Medium
**Reasoning:** Clear outcome with explicit package lists. Three parallel scripts with known structure.

## Implementation Summary
- Created `install/native/arch.sh` (38 lines) — 17 packages via pacman --needed --noconfirm
- Created `install/native/debian.sh` (41 lines) — 17 packages via apt-get install -y
- Created `install/native/fedora.sh` (45 lines) — Development Tools group + 13 packages + Docker CE from official repo
- All scripts: set -euo pipefail, docker post-install (systemctl enable, usermod -aG), logout reminder
- Deviation: Fedora Docker uses official docker-ce repo (not distro package) per strategy doc
