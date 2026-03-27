---
id: REQ-004
title: "mise install script (runtimes + AI tools)"
status: completed
claimed_at: 2026-03-27T00:00:00Z
completed_at: 2026-03-27T00:00:00Z
route: B
created_at: 2026-03-27T00:00:00Z
user_request: UR-001
batch: ivn-term-bootstrap
---

# mise install script (runtimes + AI tools)

## What

Create `install/mise.sh` that uses mise to install runtimes and npm-based AI/coding tools globally.

## Detailed Requirements

### Runtimes & Language Ecosystems

| Runtime | Notes |
|---------|-------|
| node (22+) | Floor set by codex-cli. npm comes bundled. |
| bun | Needed for oh-my-pi. Also a fast npm-compatible runtime/bundler. |
| python | mise manages the Python version. Companion tools (uv, ruff, ty) installed via brew. |
| rust | mise can manage via rustup backend. cargo (bundled) + rustup come with the toolchain. |
| go | mise manages Go versions. |
| zig | mise can manage zig versions (alternatively brew — pick one). |
| ruby | General use. |
| swift | Lower priority — primarily macOS. mise can manage it on Linux but ecosystem support is thinner. |

### AI/Coding Tools (npm-based, all need Node)

| Package | npm name | Min Node |
|---------|----------|----------|
| claude-code | @anthropic-ai/claude-code | 18+ |
| codex-cli | @openai/codex | 22+ |
| gemini-cli | @google/gemini-cli | 18+ |
| opencode | opencode-ai | — |
| pi | @mariozechner/pi-coding-agent | 20.6+ |
| oh-my-pi | @oh-my-pi/pi-coding-agent | — (uses Bun) |

### Install method

Preferred: `mise use -g npm:@openai/codex` etc. — mise manages both Node and the tool. This is cleaner for the bootstrap script.

### Global mise config

Also create/deploy `config/mise/config.toml` with global mise settings.

### AI/Coding Tool Context

The AI tools serve two purposes:
1. **Direct use** — claude-code, codex-cli, gemini-cli, opencode as standalone coding agents
2. **Testing harnesses** — pi and oh-my-pi use OAuth from claude-code, codex-cli, and gemini-cli. They provide testing/harness capabilities alongside the primary agents.

### Per-project overrides

Per-project runtime versions handled by mise via `.mise.toml` in any project directory. No changes to the bootstrap needed — mise handles this natively.

## Constraints

- Node 22+ is the floor (codex-cli requires it)
- All tools installed globally via mise
- Script should check if mise is available

## Builder Guidance

**Certainty: Firm for runtimes, Mixed for AI tools** — runtime list is explicit. AI tool npm names are specified. Zig placement (brew vs mise) is flagged as TBD in the strategy — pick mise for consistency since we're already there, but either works.

## Open Questions

- Zig: brew or mise? Strategy says either works. Suggest mise for consistency with other runtimes.
- Swift: lower priority. Include but note it may not work well on all Linux distros.

## Full Context

See plans/package-strategy.md § "mise", "AI/Coding Tool Context", "Per-Project Overrides"

## Verification

- **Source reference**: plans/package-strategy.md § "mise", "AI/Coding Tool Context", "Per-Project Overrides"
- **Pre-fix coverage**: 84% (16/19 items covered)
- **Post-fix coverage**: 100% (19/19 items covered)

| # | Item | Status |
|---|------|--------|
| 1 | node (22+), npm bundled | Full |
| 2 | bun (needed for oh-my-pi) | Full |
| 3 | python (companion tools via brew) | Full |
| 4 | rust (cargo bundled, rustup) | Full (fixed: added cargo/rustup detail) |
| 5 | go | Full |
| 6 | zig (TBD brew or mise) | Full |
| 7 | ruby | Full |
| 8 | swift (lower priority) | Full |
| 9 | claude-code (@anthropic-ai/claude-code, 18+) | Full |
| 10 | codex-cli (@openai/codex, 22+) | Full |
| 11 | gemini-cli (@google/gemini-cli, 18+) | Full |
| 12 | opencode (opencode-ai) | Full |
| 13 | pi (@mariozechner/pi-coding-agent, 20.6+) | Full |
| 14 | oh-my-pi (@oh-my-pi/pi-coding-agent, uses Bun) | Full |
| 15 | Install method: mise use -g npm:... preferred | Full |
| 16 | Global mise config (config/mise/config.toml) | Full |
| 17 | AI tool context: direct use + testing harnesses | Full (added) |
| 18 | Per-project overrides via .mise.toml | Full (added) |
| 19 | Node 22+ floor set by codex-cli | Full |
