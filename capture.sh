#!/usr/bin/env bash
# Copy live versions of the files in configs/manifest back into the repo,
# e.g. after changing the wallpaper or theme in Noctalia. Review with `git diff`.
set -euo pipefail
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DOTFILES/lib.sh"

while read -r src dest; do
    from="$HOME/$dest"; to="$DOTFILES/configs/$src"
    if [[ ! -e $from ]]; then warn "~/$dest missing, skipped"; continue; fi
    if cmp -s "$from" "$to"; then ok "$src unchanged"; continue; fi
    mkdir -p "$(dirname "$to")"
    cp "$from" "$to"
    ok "captured ~/$dest → configs/$src"
done < <(read_list "$DOTFILES/configs/manifest")
