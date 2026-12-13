#!/usr/bin/env bash
# AUR helper. CachyOS ships paru in its own repo; fall back to building from AUR.
set -euo pipefail
source "$DOTFILES/lib.sh"

if have paru; then ok "paru already installed"; exit 0; fi

if pacman -Si paru >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm paru
else
    sudo pacman -S --needed --noconfirm base-devel git
    tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
    git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
    (cd "$tmp/paru-bin" && makepkg -si --noconfirm)
fi
ok "paru installed"
