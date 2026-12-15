#!/bin/bash
# Copies these configs into place. Existing files are overwritten.
set -e
cd "$(dirname "$(readlink -f "$0")")"

LOCAL_CONFIG="$HOME/.config"
ZSH_DIR="$LOCAL_CONFIG/zsh"

mkdir -p "$LOCAL_CONFIG" "$ZSH_DIR"

# nvim config
cp -r nvim "$LOCAL_CONFIG"

# hyprland config
cp -r hypr "$LOCAL_CONFIG"

# zsh config: ~/.zshenv points zsh at ~/.config/zsh
cp .zshenv "$HOME"
cp .zshrc .p10k.zsh "$ZSH_DIR"
# so tools that edit ~/.zshrc change the real file
if [ -e "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then
    mv "$HOME/.zshrc" "$HOME/.zshrc.old"
fi
ln -sfn .config/zsh/.zshrc "$HOME/.zshrc"
