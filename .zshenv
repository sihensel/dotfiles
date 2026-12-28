# set PATH,typeset makes sure all entires are unique
typeset -U path PATH
path=($HOME/go/bin $path)
path=($HOME/.local/bin $path)
export PATH

export LANG="en_US.UTF-8"
export LC_TIME="de_DE.UTF-8"
export VISUAL="nvim"
export EDITOR="nvim"
export SUDO_EDITOR="nvim"
export TERMINAL="foot"
export BROWSER="librewolf"
export READER="$BROWSER"

export BAT_THEME="gruvbox-dark"
export GPG_TTY="$TTY"

# check the manpage of less for an explanation of each option
export LESS="-RImn"
