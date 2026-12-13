#!/usr/bin/env bash
# Copy the desktop's wallpaper, colours and monitor layout to the login screen
# (Noctalia Greeter). Normally automatic via [shell.greeter_sync] auto_sync in
# Noctalia's config.toml; run this after a fresh install, or if the login
# screen looks out of date. Must be run from inside the Noctalia desktop session.
set -euo pipefail
DOTFILES="${DOTFILES:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
source "$DOTFILES/lib.sh"

state=/var/lib/noctalia-greeter/sync.toml
logfile="$HOME/.cache/noctalia/noctalia.log"

have noctalia-greeter-apply-appearance || die "noctalia-greeter is not installed (./install.sh packages)"
pgrep -x noctalia >/dev/null              || die "Noctalia is not running; run this from the desktop session"

before="$(sudo stat -c %Y "$state" 2>/dev/null || echo 0)"
lines="$(wc -l < "$logfile" 2>/dev/null || echo 0)"
noctalia msg greeter-sync >/dev/null || die "noctalia msg greeter-sync failed"
log "Syncing desktop appearance to the login screen…"

# Noctalia logs failures but not success, so watch for a failure line and for
# the greeter's sync.toml to be rewritten.
for _ in $(seq 60); do
    sleep 1
    if err="$(tail -n +"$((lines + 1))" "$logfile" 2>/dev/null \
              | grep -iE 'greeter sync (failed|helper)|sync is already in progress|failed to stage')"; then
        die "${err##*] }"
    fi
    after="$(sudo stat -c %Y "$state" 2>/dev/null || echo 0)"
    if (( after > before )); then
        ok "login screen updated"
        exit 0
    fi
done
die "no update after 60s; check $logfile (an authorization prompt may be waiting)"
