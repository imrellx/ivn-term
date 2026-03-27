# managed by ivn-term
[[ -f ~/.config/shell/envs ]] && source ~/.config/shell/envs
[[ -f ~/.config/shell/aliases ]] && source ~/.config/shell/aliases
[[ -f ~/.config/shell/functions ]] && source ~/.config/shell/functions
[[ -f ~/.config/shell/inits ]] && source ~/.config/shell/inits
export INPUTRC=~/.config/shell/inputrc

# Auto-launch tmux on interactive login
[[ -z $TMUX ]] && { tmux attach || tmux new -s Work; }
