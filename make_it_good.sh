#!/bin/bash
# Copies these configs into place. Existing files are overwritten.
# Packages used: neovim hyprland hyprpaper waybar rofi kitty mako hyprpolkitagent
#   brightnessctl yazi mc dolphin kvantum papirus-icon-theme breeze-icons neofetch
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

# bar, notifications, file managers, neofetch
# (yazi plugin files are read-only, so replace them instead of writing into them)
cp -r --remove-destination waybar mako yazi mc Kvantum neofetch "$LOCAL_CONFIG"

# Dolphin: colours, style, mc skin, yazi launcher
cp kde/kdeglobals kde/dolphinrc "$LOCAL_CONFIG"
mkdir -p "$HOME/.local/share"
cp -r share/. "$HOME/.local/share"
./folder_icons.sh

# Dolphin: expandable list view by default
VIEW="$HOME/.local/share/dolphin/view_properties/global"
mkdir -p "$VIEW"
printf '[Dolphin]\nTimestamp=2026,12,15,14,30,0\nVersion=4\nViewMode=1\n' > "$VIEW/.directory"
if command -v setfattr >/dev/null; then
    setfattr -n 'user.kde.fm.viewproperties#1' -v "$(cat "$VIEW/.directory")" "$VIEW" || true
fi

# open folders in yazi
if command -v xdg-mime >/dev/null; then
    xdg-mime default yazi.desktop inode/directory
fi
