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
    # AUR needs paru; install it here so this step also works when run alone.
    have paru || bash "$DOTFILES/scripts/01-paru.sh"
    # No --noconfirm: review AUR PKGBUILDs when paru shows them.
    paru -S --needed "${aur[@]}"
fi
ok "packages installed"
