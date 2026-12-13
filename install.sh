#!/usr/bin/env bash
# Bootstrap a fresh CachyOS install.
#   ./install.sh            run every step in scripts/ in order
#   ./install.sh ssh apps   run only steps whose filename matches
# Every step is safe to re-run.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES
source "$DOTFILES/lib.sh"

[[ $EUID -ne 0 ]] || die "Run as your normal user, not root (steps use sudo where needed)."

for step in "$DOTFILES"/scripts/[0-9]*.sh; do
    name="$(basename "$step" .sh)"
    if (( $# )); then
        match=0
        for f in "$@"; do [[ $name == *"$f"* ]] && match=1; done
        (( match )) || continue
    fi
    log "$name"
    bash "$step" || die "$name failed; later steps were not run. Fix it, then rerun: ./install.sh ${*:-}"
done

log "Done."
