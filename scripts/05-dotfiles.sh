#!/usr/bin/env bash
# Symlink every package in stow/ into $HOME, then copy the files in configs/manifest. Any real file in the way is moved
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

# --- copied configs (see configs/manifest) ---------------------------------
while read -r src dest; do
    from="$DOTFILES/configs/$src"; to="$HOME/$dest"
    if [[ -e $to ]] && cmp -s "$from" "$to"; then ok "$dest up to date"; continue; fi
    if [[ -e $to ]]; then
        mkdir -p "$backup/$(dirname "$dest")"
        cp -a "$to" "$backup/$dest"
        warn "backed up ~/$dest"
    fi
    mkdir -p "$(dirname "$to")"
    cp "$from" "$to"
    ok "copied $src → ~/$dest"
done < <(read_list "$DOTFILES/configs/manifest")

[[ -d $backup ]] && warn "originals saved in $backup" || true
