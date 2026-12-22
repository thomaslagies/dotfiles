#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"

link_item() {
    local source="$1"
    local target="$2"

    if [[ -L "$target" && "$(readlink -- "$target")" == "$source" ]]; then
        printf 'Already linked: %s\n' "$target"
    elif [[ -e "$target" || -L "$target" ]]; then
        printf 'Skipped (destination exists): %s\n' "$target"
    else
        ln -s -- "$source" "$target"
        printf 'Linked: %s -> %s\n' "$target" "$source"
    fi
}

for name in .zshrc .aliasrc; do
    [[ -e "$DOTFILES_DIR/$name" ]] && link_item "$DOTFILES_DIR/$name" "$HOME_DIR/$name"
done

if [[ -d "$DOTFILES_DIR/.config" ]]; then
    mkdir -p "$HOME_DIR/.config"
    for source in "$DOTFILES_DIR"/.config/* "$DOTFILES_DIR"/.config/.[!.]* "$DOTFILES_DIR"/.config/..?*; do
        [[ -e "$source" || -L "$source" ]] || continue
        link_item "$source" "$HOME_DIR/.config/${source##*/}"
    done
fi
