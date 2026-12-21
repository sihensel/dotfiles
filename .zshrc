#------------------------------------------------------------------------------
# GENERAL SETTINGS
#------------------------------------------------------------------------------

unsetopt beep notify

# disable terminal flow control
setopt no_flow_control
stty -ixon 2>/dev/null

# history
HISTFILE="$HOME/.zsh-history"
HISTSIZE=10000
SAVEHIST=10000
setopt hist_ignore_all_dups
setopt hist_reduce_blanks
setopt inc_append_history
setopt hist_verify

# configure completion
# https://thevaluable.dev/zsh-completion-guide-examples/
zstyle :compinstall filename "$HOME/.zshrc"
zstyle ':completion:*:descriptions' format '%U%B%d%b%u'
zstyle ':completion:*:warnings' format '%BSorry, no matches for: %d%b'

autoload -Uz compinit
compinit
zstyle ':completion:*' menu select
setopt list_rows_first
setopt glob_complete
setopt always_to_end
setopt list_packed


#------------------------------------------------------------------------------
# INPUT MODE AND CURSOR
#------------------------------------------------------------------------------

# emacs mode
bindkey -e

# CTRL + W and CTRL + B to jump words forwards/backwards
bindkey '^W' forward-word
bindkey '^B' backward-word
# CTRL + Arrow Keys to jump words forwards/backwards
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[OC' forward-word
bindkey '^[OD' backward-word

# CTRL + Backspace to delete words backwards
bindkey '^H' backward-kill-word
# CTRL + Delete to delete words forwards
bindkey '^[[3;5~' kill-word
# Delete to delete char under cursor
bindkey '^[[3~' delete-char
# Ctrl + S to delete from cursor to end of line
bindkey '^S' kill-line

# disable Ctrl+P so you can detach from podman/docker containers
bindkey -r '^P'

# use the default cursor specified by the terminal emulator
custom-cursor-reset() {
    echo -ne '\e[0 q'
}
autoload -Uz add-zle-hook-widget && add-zle-hook-widget zle-line-init custom-cursor-reset


#------------------------------------------------------------------------------
# CUSTOM FUNCTIONS
#------------------------------------------------------------------------------

# pyenv config
if [[ $HOST == "arch-T14" ]]; then
    export PYENV_ROOT="$HOME/.pyenv"
    command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
    eval "$(pyenv init - zsh)"
    eval "$(pyenv virtualenv-init -)"
fi


#------------------------------------------------------------------------------
# COLORS AND PROMPT
#------------------------------------------------------------------------------

setopt prompt_subst

# load the VCS module, which supports git
autoload -Uz add-zsh-hook && add-zsh-hook precmd vcs_info
zstyle ':vcs_info:git:*' formats '%b '   # show the git branch

# red prompt for the root user (copy to /root/.zshrc)
if [[ $EUID = 0 ]]; then
    PROMPT='%F{red}ROOT %2~%f # '
else
    PROMPT='%F{magenta}%2~%f %F{cyan}${vcs_info_msg_0_}%f%F{red}${OS_CLOUD:+$OS_CLOUD }%f$ '
fi


#------------------------------------------------------------------------------
# ALIASES AND AUTOCOMPLETION
#------------------------------------------------------------------------------

# enable auto completions
(( $+commands[kubectl] )) && source <(kubectl completion zsh)
(( $+commands[umbriel] )) && source <(umbriel completions zsh)

# enable FZF support, default keybinds: CTRL + T, CTRL + R, ALt + C
(( $+commands[fzf] )) && source <(fzf --zsh)
# Rebind fzf-cd-widget to CTRL + G instead of ALT + C (unbind the default keybind)
bindkey -r '\ec'
bindkey '^G' fzf-cd-widget

# import aliases
[[ -f "$HOME/.zsh-alias" ]] && source "$HOME/.zsh-alias"

# load work setup if available
[[ -f "$HOME/.zsh-alias" ]] && source "$HOME/.zsh-work"

# Load syntax highlighting; should be last
[[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
