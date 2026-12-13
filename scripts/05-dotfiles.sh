#!/usr/bin/env bash
# Symlink every package in stow/ into $HOME. Any real file in the way is moved
# to ~/.dotfiles-backup/<timestamp>/ first, so nothing is overwritten.
set -euo pipefail
source "$DOTFILES/lib.sh"

have stow || sudo pacman -S --needed --noconfirm stow

backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"

for pkgdir in "$DOTFILES"/stow/*/; do
    pkg="$(basename "$pkgdir")"
    while IFS= read -r -d '' f; do
        rel="${f#"$pkgdir"}"
        target="$HOME/$rel"
        if [[ -e $target && ! -L $target ]]; then
            mkdir -p "$backup/$(dirname "$rel")"
            mv "$target" "$backup/$rel"
            warn "backed up ~/$rel"
        fi
    done < <(find "$pkgdir" \( -type f -o -type l \) -print0)

    # --no-folding: link files, never whole directories (keeps ~/.ssh keys etc. out of the repo)
    stow --no-folding -d "$DOTFILES/stow" -t "$HOME" -R "$pkg"
    ok "linked $pkg"
done

[[ -d $backup ]] && warn "originals saved in $backup" || true
