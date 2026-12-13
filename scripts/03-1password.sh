#!/usr/bin/env bash
# 1Password desktop app + CLI from the AUR, after importing 1Password's signing key.
set -euo pipefail
source "$DOTFILES/lib.sh"

FPR=3FEF9748469ADBE15DA7CA80AC2D62742012EA22   # 1Password's published Linux signing key

if ! gpg --list-keys "$FPR" >/dev/null 2>&1; then
    curl -fsSL https://downloads.1password.com/linux/keys/1password.asc | gpg --import
    gpg --list-keys "$FPR" >/dev/null 2>&1 || die "Imported key does not match expected fingerprint $FPR"
fi
ok "1Password signing key present"

paru -S --needed 1password 1password-cli
ok "1Password installed — open it and sign in (Settings → Security to enable system unlock / CLI integration)"
