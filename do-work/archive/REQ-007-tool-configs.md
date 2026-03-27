---
id: REQ-007
title: "Tool configurations (from omaterm/omadots + new tools)"
status: completed
claimed_at: 2026-03-27T00:00:00Z
completed_at: 2026-03-27T00:00:00Z
route: C
created_at: 2026-03-27T00:00:00Z
user_request: UR-001
batch: ivn-term-bootstrap
---

# Tool configurations (from omaterm/omadots + new tools)

## What

Pull config files from omaterm/omadots repos as the base, adapt with ivn-term naming. Add new configs for tools not in those repos. Follow the terminal-first ANSI passthrough theming strategy.

## Detailed Requirements

### Source repos

- **omadots** (`omacom-io/omadots`) — portable configs (shell, tmux, starship, btop, git, mise, nvim base, opencode)
- **omaterm** (`omacom-io/omaterm`) — Arch-specific overlay (nvim theme system, lazygit, starship variant, bin scripts)

Pull from these repos, adapt for ivn-term. Do NOT write configs from scratch when a working version exists in these repos.

### Theming strategy: terminal-first ANSI passthrough

The key insight from omaterm/omadots: most tools use ANSI named colors and inherit their palette from the terminal emulator. Flexoki-dark is set once at the terminal level (ghostty), and everything else picks it up automatically.

#### Tools using ANSI passthrough (pull from repos, keep ANSI approach):

| Tool | Config location | Color strategy | Source repo |
|------|----------------|----------------|-------------|
| tmux | config/tmux/tmux.conf | ANSI named colors (`blue`, `black`, `brightblack`, `default`). `bg=default` everywhere. | omadots |
| starship | config/starship.toml | ANSI named colors (`cyan`, `red`). No hex. | omadots (or omaterm variant) |
| btop | config/btop/btop.conf | `color_theme = "TTY"`, `force_tty = true`, `theme_background = false` | omadots |
| opencode | config/opencode/opencode.json | `"theme": "system"` | omadots |

**Do NOT hard-code flexoki colors into these configs.** They inherit from the terminal.

#### Tools with their own colorscheme:

| Tool | Config location | Color strategy | Source |
|------|----------------|----------------|--------|
| neovim | config/nvim/ | LazyVim base + colorscheme plugin (flexoki-dark). Transparency plugin strips backgrounds so terminal BG bleeds through. Theme selectable via ivn-term-theme. | omaterm (nvim overlay) |
| ghostty | config/ghostty/ | Flexoki-dark color scheme (hex values). This is where the ANSI palette is defined. Config-only — no binary installed. | **New** (not in omaterm) |

#### Tools NOT in omaterm/omadots (new configs needed):

| Tool | Config location | Color strategy | Notes |
|------|----------------|----------------|-------|
| vim | config/vim/ | Flexoki-dark colorscheme in vimrc | Not in omaterm. Hard-coded theme. |
| helix | config/helix/config.toml | `theme = "flexoki_dark"` (built-in) | Not in omaterm. Uses built-in theme. |
| yazi | config/yazi/ | Needs research — may support ANSI passthrough or need flexoki theme file | Not in omaterm. |
| superfile | config/superfile/ | Needs research — may support ANSI passthrough or need flexoki theme | Not in omaterm. |
| sesh | config/sesh/ | Likely no theming (session manager) | Not in omaterm. |

#### Tools with no color config (pull from repos):

| Tool | Config location | Source repo |
|------|----------------|-------------|
| git | config/git/config | omadots |
| mise | config/mise/config.toml | omadots |
| lazygit | config/lazygit/config.yml | omaterm (empty file — uses defaults) |

### Neovim config details (from omaterm)

The omaterm nvim setup includes:
- `lazyvim.json` — LazyVim extras list
- `lua/plugins/colorscheme.lua` — reads theme from `~/.config/ivn-term/nvim.theme`, defaults to flexoki-dark. Supports multiple theme plugins for switching.
- `plugin/after/transparency.lua` — strips `bg` from ~30 highlight groups so terminal background shows through
- `lua/config/options.lua` — tmux clipboard integration
- `lua/plugins/snacks-animated-scrolling.lua` — disables scroll animation
- `lua/plugins/disable-news-alert.lua` — disables news

Adapt: change `omaterm` references to `ivn-term`, set default theme to flexoki-dark (omaterm defaults to tokyonight).

### Key principles

- Flexoki-dark is the DEFAULT — no theme picker on first install
- Terminal-first: change ghostty theme → everything changes
- Only neovim has its own colorscheme (with transparency for BG passthrough)
- Ghostty is config-only tier — config ships but binary is NOT installed
- The `ivn-term-theme` script (REQ-008) only switches neovim's colorscheme

## Constraints

- All configs deployed to `~/.config/` by install.sh
- Configs pulled from repos should be complete and functional, not stripped down
- ANSI passthrough configs must NOT have flexoki hex values added
- New tool configs (yazi, superfile, helix, vim, sesh) should prefer ANSI passthrough where the tool supports it

## Builder Guidance

**Certainty: Firm for repo-sourced configs, Exploratory for new tools** — configs from omaterm/omadots are known and can be pulled directly. New tool configs (yazi, superfile, helix, vim, sesh, ghostty) need research into whether they support ANSI passthrough or need explicit flexoki colors.

**Approach:** Start by pulling all configs from omadots + omaterm. Then add new tool configs. Research yazi/superfile ANSI support before deciding their color strategy.

## Open Questions

- yazi: does it support ANSI passthrough or need a theme file?
- superfile: does it support ANSI passthrough or need a theme file?
- For tools that need explicit flexoki colors: use the flexoki-dark palette hex values from the official flexoki repo.

## Full Context

See plans/package-strategy.md § "Flexoki-Dark Theme Map", "Config-Only Tier"
Source repos: github.com/omacom-io/omaterm, github.com/omacom-io/omadots

## Verification

- **Source reference**: plans/package-strategy.md § "Flexoki-Dark Theme Map", "Config-Only Tier", repo structure + omaterm/omadots research
- **Pre-fix coverage**: 100% (16/16 original items + new theming strategy items covered)
- **Post-fix coverage**: 100%

| # | Item | Status |
|---|------|--------|
| 1 | neovim config/nvim/ (colorscheme + LazyVim) | Full |
| 2 | vim config/vim/ (colorscheme in vimrc) | Full — new config |
| 3 | helix config/helix/config.toml (theme = "flexoki_dark") | Full — new config |
| 4 | tmux config/tmux/tmux.conf — ANSI passthrough | Full — from omadots |
| 5 | starship config/starship.toml — ANSI passthrough | Full — from omadots |
| 6 | yazi config/yazi/ (needs research) | Full — new config |
| 7 | btop config/btop/btop.conf — ANSI passthrough (TTY mode) | Full — from omadots |
| 8 | lazygit config/lazygit/config.yml (empty — defaults) | Full — from omaterm |
| 9 | ghostty config/ghostty/ (flexoki-dark palette, config-only) | Full — new config |
| 10 | superfile config/superfile/ (needs research) | Full — new config |
| 11 | git config/git/config | Full — from omadots |
| 12 | mise config/mise/config.toml | Full — from omadots |
| 13 | sesh config/sesh/ | Full — new config |
| 14 | Flexoki-dark default, no theme picker on first install | Full |
| 15 | neovim uses LazyVim base with custom config | Full |
| 16 | ghostty is config-only tier (no binary installed) | Full |
| 17 | Terminal-first ANSI passthrough strategy | Full — added |
| 18 | Configs sourced from omaterm/omadots repos | Full — added |
| 19 | opencode config (theme: system) | Full — from omadots |

*Verified by do action — updated with omaterm/omadots research*
