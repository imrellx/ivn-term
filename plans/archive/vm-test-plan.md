# ivn-term VM Test Plan

## Goal

Test the full bootstrap end-to-end on fresh OrbStack VMs across all supported platforms. Two VMs per distro — one targeting bash as default shell, one targeting zsh — to verify both shell paths work. Claude drives the entire process via `orbctl` CLI with no manual intervention.

## Test Matrix

| VM Name | Distro | Source | Default Shell | Purpose |
|---------|--------|--------|---------------|---------|
| `ivn-test-arch-bash` | Arch Linux ARM | Clone from `01-template` | bash | Primary Linux, bash path |
| `ivn-test-arch-zsh` | Arch Linux ARM | Clone from `01-template` | zsh | Primary Linux, zsh path |
| `ivn-test-ubuntu-bash` | Ubuntu Noble | Fresh create | bash | Primary Linux, bash path |
| `ivn-test-ubuntu-zsh` | Ubuntu Noble | Fresh create | zsh | Primary Linux, zsh path |
| `ivn-test-fedora-bash` | Fedora | Fresh create | bash | Primary Linux, bash path |
| `ivn-test-fedora-zsh` | Fedora | Fresh create | zsh | Primary Linux, zsh path |

6 VMs total. All ARM64. None of the existing working VMs are reused.

### Arch Linux — cloned from template

`orbctl create arch` fails (image not in OrbStack registry). Instead, clone from the existing `01-template` (Arch Linux ARM, 4.1 GB). The template has git, curl, sudo, and mise pre-installed — not a bare-metal starting point, but our scripts are idempotent so this is valid. The clone uses copy-on-write so no extra disk cost.

Note: Arch ARM identifies as `ID=archarm` with `ID_LIKE=arch` in `/etc/os-release`. Our platform detection handles this via the `ID_LIKE` check.

### Sudo — verified, no issue

OrbStack automatically creates a `NOPASSWD:ALL` sudoers entry for the default user at `/etc/sudoers.d/orbstack`. Confirmed on both Ubuntu and Fedora fresh VMs. No password setup needed.

### orbctl run syntax

The `orbctl run` command does NOT support `--` as a separator. Correct syntax:
```bash
orbctl run -m VM_NAME command arg1 arg2
```

---

## Execution

### Phase 1: Create VMs

```bash
orbctl clone 01-template ivn-test-arch-bash
orbctl clone 01-template ivn-test-arch-zsh
orbctl create ubuntu:noble ivn-test-ubuntu-bash
orbctl create ubuntu:noble ivn-test-ubuntu-zsh
orbctl create fedora ivn-test-fedora-bash
orbctl create fedora ivn-test-fedora-zsh
```

### Phase 2: Pre-flight (per VM)

Capture baseline state before running anything:

```bash
orbctl run -m $VM cat /etc/os-release
orbctl run -m $VM which git curl sudo rsync unzip
orbctl run -m $VM whoami
orbctl run -m $VM bash -c 'echo $SHELL'
```

Record what's pre-installed vs missing per distro — this informs whether `ensure_git()` and early steps are actually exercised.

### Phase 3: Handle non-interactive execution

**Critical:** install.sh has interactive prompts in steps 10 (shell choice via gum/read) and 11 (interactive setup via gum confirm). In an automated `orbctl run`, stdin is not a TTY — these will hang or error.

**Strategy:** Set environment variables to pre-answer interactive prompts:

- For **bash VMs**: `IVN_SHELL_CHOICE=bash IVN_SKIP_SETUP=1`
- For **zsh VMs**: `IVN_SHELL_CHOICE=zsh IVN_SKIP_SETUP=1`

This requires adding env-var overrides to install.sh's step_10 and step_11 (a small code change before testing begins). The fallback-to-read paths must also handle non-TTY stdin gracefully.

Alternatively: run steps 1-9 automated, then run steps 10-11 separately via SSH (which provides a TTY).

### Phase 4: Step-by-step install (first distro: Ubuntu)

Start with Ubuntu (most predictable), then Fedora, then Arch. The macOS host filesystem is accessible inside VMs at the same path.

```bash
orbctl run -m ivn-test-ubuntu-bash bash /Users/imrellx/code/personal/ivn-term/install.sh
```

If the full run fails, isolate by testing individual steps. For each VM, test in this order:

| Step | What | Likely issues | Verification |
|------|------|---------------|-------------|
| 1 | Platform detection | Should work | Check PLATFORM and DISTRO values |
| 2 | Native packages | Package name mismatches | `dpkg -l` / `pacman -Q` / `rpm -q` for each expected package |
| 3 | Install Homebrew | ARM64 Linux path, slow | `which brew`, `brew --version` |
| 4 | Brew packages | Some formulae may not exist on ARM | `brew list` vs expected 26 packages |
| 5 | Install mise | Should work | `which mise`, `mise --version` |
| 6 | mise runtimes | swift likely broken on ARM | `mise ls` — check all 8 runtimes |
| 7 | Font install | Needs unzip + curl | `fc-list \| grep BlexMono` |
| 8 | Deploy configs | Needs rsync | Check all 17+ config files exist |
| 9 | Deploy bin scripts | Should work | `ls -la ~/.local/bin/ivn-term-*` |
| 10 | Shell choice | Non-interactive handling | `echo $SHELL`, `grep $USER /etc/passwd` |
| 11 | Interactive setup | Non-interactive handling | Verify skip works cleanly |

### Phase 5: Fix loop

For each failure:
1. Capture full error output to `tmp/test-results/{vm-name}-step{N}.log`
2. Diagnose root cause
3. Fix the script on the host (edits immediately visible in VM via shared filesystem)
4. Re-run the failing step in the same VM to verify
5. Log the fix: what broke, why, what changed
6. Continue to next step

After completing one distro, apply lessons to the next (many fixes will be shared).

### Phase 6: Verification suite (per VM)

After install completes, run the full verification battery. Results logged to `tmp/test-results/{vm-name}-verify.log`.

#### 6a. Core binaries
```bash
for bin in nvim vim helix tmux starship fzf eza zoxide gum lazygit lazydocker gh jq btop tldr yazi uv ruff; do
  which $bin 2>&1
done
```

#### 6b. mise runtimes + AI tools
```bash
mise ls
# Verify at minimum: node (22+), bun, python, rust, go, zig, ruby
# AI tools:
mise which claude-code 2>&1
mise which codex 2>&1
mise which gemini-cli 2>&1
```

#### 6c. Config deployment (all 17+ files)
```bash
for f in \
  ~/.config/tmux/tmux.conf \
  ~/.config/starship.toml \
  ~/.config/btop/btop.conf \
  ~/.config/git/config \
  ~/.config/mise/config.toml \
  ~/.config/lazygit/config.yml \
  ~/.config/ghostty/config \
  ~/.config/helix/config.toml \
  ~/.config/vim/vimrc \
  ~/.config/yazi/yazi.toml \
  ~/.config/superfile/config.toml \
  ~/.config/sesh/sesh.toml \
  ~/.config/opencode/opencode.json \
  ~/.config/nvim/init.lua \
  ~/.config/nvim/lua/config/options.lua \
  ~/.config/nvim/lua/plugins/colorscheme.lua \
  ~/.config/nvim/lua/plugins/transparency.lua \
  ~/.config/shell/aliases \
  ~/.config/shell/envs \
  ~/.config/shell/functions \
  ~/.config/shell/inits \
  ~/.config/shell/inputrc \
  ~/.config/shell/zoptions; do
  test -f "$f" && echo "OK: $f" || echo "MISSING: $f"
done
```

#### 6d. .bashrc / .zshrc deployed with marker
```bash
grep "managed by ivn-term" ~/.bashrc
grep "managed by ivn-term" ~/.zshrc
```

#### 6e. Shell config layer loads correctly

**Bash VMs:**
```bash
bash -l -c '
  type ll          # aliases loaded
  echo $EDITOR     # envs loaded (should be nvim)
  type mkcd        # functions loaded
  which starship   # inits ran (starship on PATH)
  echo $XDG_CONFIG_HOME  # XDG set
'
```

**Zsh VMs:**
```bash
zsh -l -c '
  type ll
  echo $EDITOR
  type mkcd
  which starship
  echo $XDG_CONFIG_HOME
'
```

#### 6f. Bin scripts exist and are executable
```bash
for s in ivn-term-refresh ivn-term-setup ivn-term-ssh ivn-term-theme; do
  test -x ~/.local/bin/$s && echo "OK: $s" || echo "FAIL: $s"
done
```

#### 6g. Font installed
```bash
fc-list | grep -i BlexMono
```

#### 6h. Docker (Linux only)
```bash
systemctl is-active docker
groups | grep docker
docker --version
```

#### 6i. Shell default set correctly
```bash
getent passwd $(whoami) | cut -d: -f7
```

#### 6j. Tool config smoke tests
```bash
# tmux can parse its config
tmux -f ~/.config/tmux/tmux.conf start-server \; kill-server 2>&1

# nvim can start and load config (headless)
nvim --headless -c 'echo "OK"' -c 'qa' 2>&1

# starship can render
starship prompt 2>&1
```

### Phase 7: Idempotency test

Re-run install.sh on at least one VM per distro (use the bash VMs). Verify:
- Exits 0 (no errors on second run)
- "already installed" messages for brew, mise, etc.
- Configs overwritten without backup collision
- No duplicate entries in PATH or /etc/shells

```bash
# Run again on the same VM
orbctl run -m ivn-test-ubuntu-bash bash /Users/imrellx/code/personal/ivn-term/install.sh
# Then re-run verification suite
```

### Phase 8: curl-pipe test

Test the `curl | bash` code path on one fresh VM. This exercises the repo-resolution logic (clone to `~/.ivn-term`).

```bash
# Create a throwaway VM
orbctl create ubuntu:noble ivn-test-curl-pipe

# Simulate curl-pipe by running install.sh without the repo context
orbctl run -m ivn-test-curl-pipe bash -c 'bash <(cat /Users/imrellx/code/personal/ivn-term/install.sh)'
```

Note: True `curl | bash` requires the repo to be pushed to GitHub. The above simulates the same code path (BASH_SOURCE won't resolve to a repo directory). If the repo URL placeholder (`YOUR_USER`) blocks the clone, the test verifies the error handling for that case — still useful.

Verify:
- Script detects it's in curl-pipe mode
- Attempts to clone to `~/.ivn-term`
- Either succeeds (if URL configured) or fails gracefully with a clear error

### Phase 9: macOS verification

Test on the local Mac (limited — don't overwrite real configs):

```bash
# Platform detection
bash -c 'source install.sh; detect_platform; echo $PLATFORM $DISTRO'

# Step 2 should be skipped
# brew.sh should run without errors (packages likely already installed)
bash install/brew.sh

# Test config deployment to a temp dir
TEMP_HOME=$(mktemp -d)
HOME=$TEMP_HOME bash -c '
  source install.sh
  IVN_TERM_DIR=/Users/imrellx/code/personal/ivn-term
  step_08_deploy_configs
  step_09_deploy_bin
  ls -la $HOME/.config/ $HOME/.local/bin/
'
rm -rf "$TEMP_HOME"

# Bin script smoke test (safe — just check help/usage)
bash bin/ivn-term-theme <<< ""
```

### Phase 10: Full clean re-run

After all fixes are applied:
1. Delete all 6 test VMs + curl-pipe VM
2. Recreate fresh (clone Arch from template, create Ubuntu + Fedora)
3. Run install.sh end-to-end without intervention on all 6
4. Run full verification suite on all 6
5. All checks must pass

### Phase 11: Cleanup

```bash
orbctl delete -f ivn-test-arch-bash ivn-test-arch-zsh
orbctl delete -f ivn-test-ubuntu-bash ivn-test-ubuntu-zsh
orbctl delete -f ivn-test-fedora-bash ivn-test-fedora-zsh
orbctl delete -f ivn-test-curl-pipe
```

Commit all fixes. Update CHANGELOG.

---

## Results Tracking

All test output is captured to `tmp/test-results/` (gitignored). Structure:

```
tmp/test-results/
  ivn-test-ubuntu-bash/
    preflight.log
    install.log
    verify.log
    idempotency.log
  ivn-test-ubuntu-zsh/
    ...
  ivn-test-fedora-bash/
    ...
  ivn-test-fedora-zsh/
    ...
  ivn-test-arch-bash/
    ...
  ivn-test-arch-zsh/
    ...
  ivn-test-curl-pipe/
    install.log
  fixes.md          # Running log: what broke, why, what was changed
  summary.md        # Final pass/fail matrix across all VMs
```

---

## Known Risk Areas

| Area | Expected Issue | Impact |
|------|---------------|--------|
| Arch package names | Written from docs, not verified with `pacman -Ss` | Step 2 fails |
| Fedora docker-ce repo | GPG key URL or repo config may be wrong | Step 2 fails |
| `superfile` in brew | May not exist on Linux ARM Homebrew | Step 4 warns |
| `sesh` in brew | Relatively new, may be missing | Step 4 warns |
| `ty` in brew | Very new (Astral), may not be packaged yet | Step 4 warns |
| `swift` via mise | Linux ARM support is thin | Step 6 warns |
| `rsync` not pre-installed | Minimal VMs may lack it | Step 8 fails |
| `unzip` not pre-installed | Needed for font install on Linux | Step 7 fails |
| Homebrew on ARM Linux | Installs to /home/linuxbrew/.linuxbrew, slow first run | Step 3 slow |
| `chsh` in non-interactive VM | May prompt for password | Step 10 hangs |
| `gum` not available until step 4 | Steps 1-3 must use echo/read fallbacks only | Should be fine |
| `NONINTERACTIVE=1` for brew | Must suppress all prompts | Should be fine |
| Arch template not bare | `01-template` has git, curl, mise pre-installed | Arch tests less pure |
| Non-interactive stdin | Steps 10+11 use gum/read, no TTY in orbctl run | Hangs without fix |
| `YOUR_USER` placeholder | curl-pipe clone URL has placeholder, not real GitHub user | Clone will fail |

## Success Criteria

Per VM, all of these must pass:

- [ ] install.sh exits 0
- [ ] All 26 brew formulae installed (or gracefully skipped with logged reason)
- [ ] `mise ls` shows node (22+), bun, python, rust, go, zig, ruby (swift: best-effort)
- [ ] AI tools installed: `claude-code`, `codex`, `gemini-cli` (at minimum)
- [ ] All 23 config files present in `~/.config/`
- [ ] `.bashrc` and `.zshrc` deployed with `managed by ivn-term` marker
- [ ] Shell config layer loads: aliases, envs (EDITOR, XDG), functions, inits
- [ ] `~/.local/bin/ivn-term-*` — 4 bin scripts, all executable
- [ ] Correct default shell set (bash or zsh per VM)
- [ ] Font installed: `fc-list | grep BlexMono` returns results
- [ ] Docker service active + user in docker group
- [ ] Tool configs parse without errors (tmux, nvim, starship)
- [ ] Idempotency: second run exits 0 with no errors
- [ ] curl-pipe: repo-resolution logic exercises correctly

## Estimated Time

- VM creation: ~2 min (6 VMs)
- Homebrew install per VM: ~5-10 min (first run downloads everything)
- Brew packages: ~10-15 min per VM
- mise runtimes: ~5-10 min per VM
- Fix iterations: variable
- Full re-run after fixes: ~30 min per distro
- Verification suite: ~5 min per VM

Total: 3-5 hours for the full cycle depending on how many issues surface.
