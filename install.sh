#!/bin/bash

# creates symbolic links for my dotfiles so all files can stay in the dotfiles folder
# WARNING: this script will overwrite existing files

dot_dir="$HOME/dotfiles"   # FULL path to the repo

# see https://archive.md/TRzn4
while getopts ":p:" opt; do
    case $opt in
        p)
            dot_dir=$OPTARG
        ;;
        \?)
            echo "Invalid option: -$OPTARG" >&2
            exit 1
            ;;
        :)
            echo "Option -$OPTARG requires an argument." >&2
            exit 1
            ;;
    esac
done

# check if dotfiles repo exists
if [ ! -d "$dot_dir" ]
then
    echo "Directory '${dot_dir}' not found, you can specify a path with -p"
    exit 1
fi

# make sure to start in the home directory
cd "$HOME" || exit 1

# start creating symlinks
# files in $HOME
for i in .tigrc .zshrc .zshenv .zsh-alias
do
    if [ -f "$i" ]; then
        rm -f "$i"
    fi
    ln -sf "$dot_dir/$i" "$i"
done

# create symlink for the user.js file
ln -sf "$dot_dir/librewolf/user.js" "$HOME"/.config/librewolf/librewolf/*.default-release

# $HOME/.config
if [ ! -d "$HOME/.config" ]
then
    mkdir -p "$HOME/.config"
fi

cd "$HOME/.config" || exit 1

for i in alacritty fontconfig foot ghostty imv mango mpd noctalia nvim rmpc rofi umbriel xdg-desktop-portal yazi mimeapps.list user-dirs.conf user-dirs.dirs
do
    if [ -d "$i" ] || [ -f "$i" ]; then
        rm -rf "$i"
    fi
    ln -sf "$dot_dir/$i" "$i"
done

# state directory for mpd
mkdir -p "$HOME/.local/state/mpd"

# wrap up
unset "$dot_dir"
cd "$HOME" || exit 1
echo "All done, no errors."
exit 0
