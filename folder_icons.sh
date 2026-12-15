#!/bin/bash
# Papirus icons with violet folders, as a theme in your home folder (no root).
set -e
SRC=/usr/share/icons/Papirus
DST="$HOME/.local/share/icons/Papirus-RosePine"
[ -d "$SRC" ] || { echo "papirus-icon-theme is not installed, skipping folder icons"; exit 0; }

dirs=()
for d in "$SRC"/*x*/places; do
    size=$(basename "$(dirname "$d")")
    case $size in *@*) continue ;; esac
    [ -e "$d/folder-violet.svg" ] || continue
    out="$DST/$size/places"
    mkdir -p "$out"
    dirs+=("$size")
    for f in "$d"/folder-violet*.svg; do
        name=$(basename "$f")
        ln -sfn "$f" "$out/${name/folder-violet/folder}"
    done
    ln -sfn "$d/folder-violet.svg" "$out/inode-directory.svg"
    for n in home desktop; do
        if [ -e "$d/user-violet-$n.svg" ]; then ln -sfn "$d/user-violet-$n.svg" "$out/user-$n.svg"; fi
    done
done

{
    printf '[Icon Theme]\nName=Papirus-RosePine\nComment=Papirus with violet folders\n'
    printf 'Inherits=Papirus-Dark,breeze-dark,hicolor\nDirectories='
    printf '%s/places,' "${dirs[@]}" | sed 's/,$//'
    echo
    for s in "${dirs[@]}"; do
        printf '\n[%s/places]\nContext=Places\nSize=%s\nType=Fixed\n' "$s" "${s%%x*}"
    done
} > "$DST/index.theme"
