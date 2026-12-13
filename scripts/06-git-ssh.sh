#!/usr/bin/env bash
# Git identity, an ed25519 SSH key for this machine, and upload it to GitHub.
set -euo pipefail
source "$DOTFILES/lib.sh"

have gh || sudo pacman -S --needed --noconfirm github-cli

# --- git identity (kept out of the repo, in ~/.gitconfig) -------------------
if [[ ! -e $HOME/.gitconfig ]]; then
    printf '[include]\n    path = ~/.config/git/shared.gitconfig\n' > "$HOME/.gitconfig"
fi
git config --global --get user.name  >/dev/null || { read -rp "  git user.name: "  n; git config --global user.name  "$n"; }
git config --global --get user.email >/dev/null || { read -rp "  git user.email: " e; git config --global user.email "$e"; }
ok "git identity: $(git config --global user.name) <$(git config --global user.email)>"

# --- ssh agent ---------------------------------------------------------------
systemctl --user enable --now ssh-agent.socket
export SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-$XDG_RUNTIME_DIR/ssh-agent.socket}"
ok "ssh-agent.socket enabled"

# --- key ---------------------------------------------------------------------
key="$HOME/.ssh/id_ed25519"
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
if [[ ! -f $key ]]; then
    log "Generating SSH key (set a passphrase; the agent remembers it per session)"
    ssh-keygen -t ed25519 -C "$(whoami)@$(hostname)" -f "$key"
fi
ok "key: $key"

# --- GitHub ------------------------------------------------------------------
if ! gh auth status -h github.com >/dev/null 2>&1; then
    gh auth login -h github.com -p ssh -w --skip-ssh-key -s admin:public_key
fi
if ! gh auth status -h github.com 2>&1 | grep -q admin:public_key; then
    gh auth refresh -h github.com -s admin:public_key
fi

pub="$(cut -d' ' -f1,2 "$key.pub")"
if gh ssh-key list | grep -qF "${pub#* }"; then
    ok "key already on GitHub"
else
    gh ssh-key add "$key.pub" --title "$(hostname) $(date +%F)"
    ok "key uploaded to GitHub"
fi

# Pin GitHub's host keys from its API (over HTTPS) instead of trusting on first use.
if ! ssh-keygen -F github.com >/dev/null 2>&1; then
    gh api meta --jq '.ssh_keys[]' | sed 's/^/github.com /' >> "$HOME/.ssh/known_hosts"
    ok "added github.com host keys to known_hosts"
fi

ssh -T git@github.com 2>&1 | grep -q "successfully authenticated" \
    && ok "ssh -T git@github.com works" \
    || warn "ssh test to GitHub did not succeed; try: ssh -T git@github.com"
