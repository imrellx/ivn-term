# Align ivn-term shell configs with omadots upstream

## Context

ivn-term was built from omadots as a starting point, but the `config/shell/` files diverged significantly. The shell configs (inputrc, zoptions, aliases, functions) are missing many features from omadots — completion settings, keybindings, tmux layout functions, fzf aliases, etc. This plan brings them back in line while preserving ivn-term improvements. We are NOT changing `envs` or `inits` — those are already better than omadots.

## Decisions (confirmed with user)

- **ga/gd**: Replace `git add`/`git diff` aliases with omadots' worktree functions `ga()`/`gd()`
- **opencode**: Add `alias c='opencode'`
- **ls**: Adopt omadots long format: `eza -lh --group-directories-first --icons=auto`

## Implementation order

### Step 1: `config/shell/inputrc`

Pure additive — ivn-term is a subset of omadots. Add all missing settings.

**Add:**
- `set completion-prefix-display-length 2`
- `set show-all-if-unmodified on`
- Arrow key history search (`"\e[A"`, `"\e[B"`, `"\e[C"`, `"\e[D"`)
- `set match-hidden-files off`
- `set page-completions off`
- `set completion-query-items 200`
- `set visible-stats on`
- `set skip-completed-text on`

**Keep all existing settings.** Reorder into logical groups with comments.

### Step 2: `config/shell/zoptions`

Additive with ivn-term extras preserved.

**Add from omadots:**
- `bindkey -e` (emacs keybindings)
- `setopt COMBINING_CHARS`
- All `zstyle` completion config (case-insensitive, hidden files, list-prompt, file-list, colored listings)
- `setopt MENU_COMPLETE`, `AUTO_MENU`, `COMPLETE_IN_WORD`, `ALWAYS_TO_END`
- Arrow key bindings for history search
- `setopt CHASE_LINKS`
- `setopt HIST_IGNORE_ALL_DUPS`, `HIST_REDUCE_BLANKS`, `HIST_VERIFY`
- `setopt INTERACTIVE_COMMENTS`

**Keep ivn-term extras:**
- `setopt correct`
- `setopt hist_ignore_space`
- `HISTFILE`, `HISTSIZE`, `SAVEHIST`

### Step 3: `config/shell/aliases`

Most conflicts. All resolved per user decisions above.

**Changes:**
- `alias ls='eza'` → `alias ls='eza -lh --group-directories-first --icons=auto'`
- Remove `alias ga='git add'` and `alias gd='git diff'` (replaced by worktree functions in Step 4)
- Add `alias ....='cd ../../..'`
- Add `alias ff="fzf --preview 'bat --style=numbers --color=always {}'"` and `alias eff='$EDITOR "$(ff)"'`
- Add `alias g='git'`, `alias gcm='git commit -m'`, `alias gcam='git commit -a -m'`
- Add `alias lzd='lazydocker'`
- Add `n()` function (nvim with `.` default)
- Add `alias cx='printf "\033[2J\033[3J\033[H" && claude --allow-dangerously-skip-permissions'`
- Add `alias c='opencode'`

**Keep unchanged:** `ll`, `la`, `lt`, `gs`, `gc`, `gp`, `gl`, `gco`, `dk`, `dkc`, `v`, `vi`, `t`, `cat=bat`, `grep`

### Step 4: `config/shell/functions`

Keep all 3 ivn-term functions. Add all omadots functions. Fix duplicate `img2png()` bug.

**Keep:**
- `mkcd()`, `extract()`, `port()`

**Add from omadots:**
- `iso2sd()`, `format-drive()`
- `transcode-video-1080p()`, `transcode-video-4K()`
- `img2jpg()`, `img2jpg-small()`, `img2jpg-medium()`, `img2png()` (single definition only)
- `fip()`, `dip()`, `lip()` (SSH port forwarding)
- `tdl()`, `tdlm()`, `tsl()` (tmux layouts)
- `ga()`, `gd()` (git worktree helpers)
- `git-id()` (git identity via gum)

## Files to modify

1. `config/shell/inputrc`
2. `config/shell/zoptions`
3. `config/shell/aliases`
4. `config/shell/functions`

## Files NOT modified

- `config/shell/envs` — already better than omadots (XDG, Homebrew detection, dedup PATH)
- `config/shell/inits` — already handles zoxide/starship/mise/fzf init correctly
- `.bashrc` / `.zshrc` — already updated with tmux auto-launch

## Verification

After all 4 files are updated:
1. Copy updated files to the existing `ivn-test` OrbStack VM
2. Source `.bashrc` in a new bash session — verify no errors
3. Verify `t` alias launches tmux
4. Verify arrow-up history search works in bash
5. Verify `ls` shows long format with icons
6. Verify `ff` opens fzf with bat preview
7. Verify `tdl` function is available inside tmux
