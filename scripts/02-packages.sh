#!/usr/bin/env bash
# Install everything in packages/pacman.txt and packages/aur.txt.
set -euo pipefail
source "$DOTFILES/lib.sh"

mapfile -t repo < <(read_list "$DOTFILES/packages/pacman.txt")
mapfile -t aur  < <(read_list "$DOTFILES/packages/aur.txt")

if (( ${#repo[@]} )); then
    sudo pacman -Syu --needed "${repo[@]}"
fi
if (( ${#aur[@]} )); then
    # No --noconfirm: review AUR PKGBUILDs when paru shows them.
    paru -S --needed "${aur[@]}"
fi
ok "packages installed"
