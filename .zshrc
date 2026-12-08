#------------------------------------------------------------------------------
# GENERAL SETTINGS
#------------------------------------------------------------------------------

unsetopt beep notify
[[ $- == *i* ]] && stty stop undef

# disable terminal flow control
setopt no_flow_control
stty -ixon 2>/dev/null

# history
HISTFILE=~/.histfile
HISTSIZE=10000
SAVEHIST=10000
setopt hist_ignore_all_dups

# configure completion
# https://thevaluable.dev/zsh-completion-guide-examples/
zstyle :compinstall filename '${HOME}/.zshrc'
zstyle ':completion:*:descriptions' format '%U%B%d%b%u'
zstyle ':completion:*:warnings' format '%BSorry, no matches for: %d%b'

autoload -Uz compinit
compinit
zstyle ':completion:*' menu select
setopt list_rows_first
setopt glob_complete
setopt always_to_end
setopt list_packed
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}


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

# use the default cursor specified by the terminal emulator
zle-line-init() {
    echo -ne '\e[0 q'
}
zle -N zle-line-init


#------------------------------------------------------------------------------
# CUSTOM FUNCTIONS
#------------------------------------------------------------------------------

# show current OS_CLOUD environment variable in prompt
function parse_os_cloud() {
    printenv | grep -e 'OS_CLOUD' 2> /dev/null | sed -e 's/.*=\(.*\)/(\1)/'
}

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

autoload -U colors && colors
setopt prompt_subst

# load the SVC module, which supports git
autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats '%b '   # show the git branch

# red prompt for the root user (copy to /root/.zshrc)
if [[ $EUID = 0 ]]; then
    export PROMPT='%F{red}ROOT %2~%f # '
else
    export PROMPT='%F{magenta}%2~%f %F{cyan}${vcs_info_msg_0_}%f%F{red}$(parse_os_cloud)%f$ '
fi


#------------------------------------------------------------------------------
# ALIASES AND AUTOCOMPLETION
#------------------------------------------------------------------------------

# enable kubectl auto completion
source <(kubectl completion zsh)

# enable FZF support, default keybinds: CTRL + T, CTRL + R, ALt + C
eval "$(fzf --zsh)"
# Rebind fzf-cd-widget to CTRL + G instead of ALT + C (unbind the default keybind)
bindkey -r '\ec'
bindkey '^G' fzf-cd-widget

# import aliases
source ~/.zsh-alias

# load work setup if available
if [ -s ~/.zsh-work ]; then
    source ~/.zsh-work
fi

# Load syntax highlighting; should be last
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
