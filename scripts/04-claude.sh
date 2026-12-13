#!/usr/bin/env bash
# Claude Code via the native installer (installs to ~/.local/bin, self-updates).
set -euo pipefail
source "$DOTFILES/lib.sh"

if have claude || [[ -x $HOME/.local/bin/claude ]]; then
    ok "Claude Code already installed"
else
    curl -fsSL https://claude.ai/install.sh | bash
    ok "Claude Code installed — run 'claude' to log in"
fi

# Seed settings only if missing. Not symlinked: Claude Code rewrites this file itself.
mkdir -p "$HOME/.claude"
if [[ ! -e $HOME/.claude/settings.json ]]; then
    cp "$DOTFILES/configs/claude/settings.json" "$HOME/.claude/settings.json"
    ok "seeded ~/.claude/settings.json"
fi
