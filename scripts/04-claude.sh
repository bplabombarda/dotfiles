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

# ~/.claude/settings.json is applied by 05-dotfiles via configs/manifest.
