#!/bin/bash
# Sets up this desktop on Arch Linux. Safe to run again.
#   - packages: already installed or not in the Arch repos -> skipped
#   - configs: existing files are OVERWRITTEN by the ones in this repo
#   - system settings: only changed if not already set
set -e
cd "$(dirname "$(readlink -f "$0")")"

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this as your normal user, not as root. It asks for sudo when needed."
    exit 1
fi

LOCAL_CONFIG="$HOME/.config"
LOCAL_SHARE="$HOME/.local/share"
ZSH_DIR="$LOCAL_CONFIG/zsh"
ME="$(id -un)"
NOTES=()

step() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }
note() { NOTES+=("$*"); echo "  ! $*"; }

# ---------------------------------------------------------------- packages
PACKAGES=(
    # desktop
    hyprland hyprpaper waybar rofi kitty mako libnotify hyprpolkitagent
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk xdg-utils qt6-wayland
    grim slurp wl-clipboard brightnessctl playerctl htop
    # sound, network, bluetooth
    pipewire-pulse wireplumber networkmanager bluez bluez-utils
    # file managers, with previews and icons
    yazi mc dolphin kvantum papirus-icon-theme breeze-icons
    ffmpeg poppler 7zip imagemagick
    # fonts
    ttf-jetbrains-mono ttf-jetbrains-mono-nerd noto-fonts-emoji
    # shell
    zsh git
    # neovim, and what its plugins and language servers need
    neovim ripgrep tree-sitter-cli base-devel clang go python nodejs npm curl unzip
    # maintenance, fetch tool, folder view settings
    pacman-contrib attr neofetch pwvucontrol
)
# Intel graphics drivers, only on Intel graphics
if grep -qs 0x8086 /sys/class/drm/card*/device/vendor; then
    PACKAGES+=(intel-media-driver vulkan-intel)
fi

install_packages() {
    local missing=() wanted=() p
    # pacman -T prints only what is not installed
    mapfile -t missing < <(pacman -T "${PACKAGES[@]}" || true)
    if [ ${#missing[@]} -eq 0 ]; then
        echo "  all installed"
        return
    fi
    echo "  missing: ${missing[*]}"
    # Refresh and update first: installing without updating can break Arch
    if ! sudo pacman -Syu; then
        note "System update failed or was cancelled, so no packages were installed"
        return
    fi
    for p in "${missing[@]}"; do
        if pacman -Si "$p" >/dev/null 2>&1; then
            wanted+=("$p")
        else
            note "$p is not in the Arch repos, skipped"
        fi
    done
    [ ${#wanted[@]} -eq 0 ] && return
    sudo pacman -S --needed "${wanted[@]}" || note "Some packages were not installed: ${wanted[*]}"
}

step "Packages"
if command -v pacman >/dev/null; then
    install_packages
else
    note "pacman not found, packages skipped"
fi

# ---------------------------------------------------------------- zsh
clone() { # url, folder
    if [ -d "$2" ]; then
        echo "  already there: $(basename "$2")"
    elif command -v git >/dev/null; then
        git clone --depth=1 "$1" "$2" || note "Could not download $1"
    else
        note "git not found, could not download $1"
    fi
}

step "oh-my-zsh and powerlevel10k"
mkdir -p "$ZSH_DIR"
clone https://github.com/ohmyzsh/ohmyzsh.git "$ZSH_DIR/.oh-my-zsh"
if [ -d "$ZSH_DIR/.oh-my-zsh" ]; then
    clone https://github.com/romkatv/powerlevel10k.git "$ZSH_DIR/.oh-my-zsh/custom/themes/powerlevel10k"
fi

# ---------------------------------------------------------------- configs
step "Configs"
# yazi plugin files are read-only, so replace files instead of writing into them
cp -r --remove-destination nvim hypr waybar rofi kitty mako yazi mc Kvantum neofetch "$LOCAL_CONFIG"

# ~/.zshenv points zsh at ~/.config/zsh
cp .zshenv "$HOME"
cp .zshrc .p10k.zsh "$ZSH_DIR"
# so tools that edit ~/.zshrc change the real file
if [ -e "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then
    mv "$HOME/.zshrc" "$HOME/.zshrc.old"
fi
ln -sfn .config/zsh/.zshrc "$HOME/.zshrc"

# Dolphin colours and style, mc skin, yazi launcher
cp kde/kdeglobals kde/dolphinrc "$LOCAL_CONFIG"
mkdir -p "$LOCAL_SHARE"
cp -r share/. "$LOCAL_SHARE"
./folder_icons.sh

# Dolphin: expandable list view by default
VIEW="$LOCAL_SHARE/dolphin/view_properties/global"
mkdir -p "$VIEW"
printf '[Dolphin]\nTimestamp=2026,12,15,14,30,0\nVersion=4\nViewMode=1\n' > "$VIEW/.directory"
if command -v setfattr >/dev/null; then
    setfattr -n 'user.kde.fm.viewproperties#1' -v "$(cat "$VIEW/.directory")" "$VIEW" || true
fi

# open folders in yazi
if command -v xdg-mime >/dev/null; then
    xdg-mime default yazi.desktop inode/directory
fi
echo "  done"

# ---------------------------------------------------------------- system
enable_timer() { # unit, what it does
    if ! systemctl cat "$1" >/dev/null 2>&1; then
        note "$1 not found, skipped ($2)"
    elif systemctl is-enabled --quiet "$1"; then
        echo "  already on: $2"
    else
        sudo systemctl enable --now "$1" || note "Could not turn on $1"
    fi
}

step "System settings"
if command -v systemctl >/dev/null; then
    enable_timer fstrim.timer "weekly SSD trim"
    enable_timer paccache.timer "weekly package cache cleanup"
fi

if id -nG "$ME" | grep -qw wheel; then
    echo "  already in the wheel group"
elif getent group wheel >/dev/null; then
    sudo usermod -aG wheel "$ME" || note "Could not add $ME to the wheel group"
fi

ZSH_BIN="$(command -v zsh || true)"
case "$(getent passwd "$ME" | cut -d: -f7)" in
    */zsh) echo "  zsh is already the login shell" ;;
    *)
        if [ -n "$ZSH_BIN" ]; then
            sudo usermod -s "$ZSH_BIN" "$ME" || note "Could not make zsh the login shell"
        else
            note "zsh not found, login shell not changed"
        fi
        ;;
esac

# wallpapers are not in this repo
for f in cbpnk.jpg whalepnk.jpg; do
    [ -e "$HOME/pics/$f" ] || note "Wallpaper missing: put $f in ~/pics"
done

# ---------------------------------------------------------------- summary
step "Finished"
if [ ${#NOTES[@]} -gt 0 ]; then
    echo "Skipped or failed:"
    printf '  - %s\n' "${NOTES[@]}"
fi
echo "Restart the computer to apply everything."
