#!/usr/bin/env bash
# Default applications (writes ~/.config/mimeapps.list — intentionally not stowed,
# because xdg-mime rewrites the file and would replace a symlink).
set -euo pipefail
source "$DOTFILES/lib.sh"

BROWSER=firefox.desktop
EDITOR_APP=dev.zed.Zed.desktop

desktop_exists() {
    [[ -e /usr/share/applications/$1 || -e $HOME/.local/share/applications/$1 ]]
}

if desktop_exists "$BROWSER"; then
    xdg-settings set default-web-browser "$BROWSER"
    xdg-mime default "$BROWSER" text/html application/xhtml+xml \
        x-scheme-handler/http x-scheme-handler/https x-scheme-handler/about application/pdf
    ok "browser: $BROWSER"
else
    warn "$BROWSER not found, skipping browser"
fi

if desktop_exists "$EDITOR_APP"; then
    xdg-mime default "$EDITOR_APP" text/plain text/markdown application/json \
        application/x-shellscript text/x-python application/toml application/x-yaml
    ok "text editor: $EDITOR_APP"
else
    warn "$EDITOR_APP not found, skipping editor"
fi
