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

# --- fish plugins (stow/fish/.config/fish/fish_plugins) -----------------------
# Fisher itself comes from the cachyos-fish-config package, so it isn't in the list.
if have fish && fish -c 'type -q fisher' 2>/dev/null; then
    fish -c 'fisher update' </dev/null >/dev/null && ok "fish plugins up to date" || warn "fisher update failed; run: fisher update"
else
    warn "fisher not found; fish plugins not installed"
fi

# Tide prompt style. Tide keeps it in fish_variables (untracked), so reapply it here.
# To change it: run `tide configure`, then paste the --auto command it prints below.
if have fish && fish -c 'type -q tide' 2>/dev/null; then
    fish -c "tide configure --auto --style=Lean --prompt_colors='True color' --show_time='24-hour format' \
        --lean_prompt_height='Two lines' --prompt_connection=Disconnected --prompt_spacing=Compact \
        --icons='Few icons' --transient=No" </dev/null >/dev/null \
        && ok "Tide prompt configured" || warn "tide configure failed"
fi

# --- T3 Code theme ----------------------------------------------------------
# The theme file is copied above; selecting it lives in T3's own settings.json.
# ~/.t3/bin/t3 only appears after T3's first launch, so call its bundled CLI directly.
t3app=/opt/t3code-bin/t3code
if [[ -x $t3app ]]; then
    t3() { T3CODE_HOME="${T3CODE_HOME:-$HOME/.t3}" ELECTRON_RUN_AS_NODE=1 \
        "$t3app" /opt/t3code-bin/resources/app.asar/apps/server/dist/bin.mjs "$@"; }
    if t3 theme show 2>/dev/null | grep -q '^Environment theme: "rose-pine"'; then
        ok "T3 Code theme already rose-pine"
    elif t3 theme set rose-pine >/dev/null 2>&1; then
        ok "set T3 Code theme to rose-pine"
    else
        warn "could not set T3 Code theme; run: ~/.t3/bin/t3 theme set rose-pine"
    fi
fi

[[ -d $backup ]] && warn "originals saved in $backup" || true
