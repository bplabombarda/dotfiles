#!/usr/bin/env bash
# Switch the login screen from SDDM (CachyOS default) to greetd + Noctalia Greeter.
# Relies on 02-packages (greetd, noctalia-greeter) and 08-system
# (/etc/greetd/config.toml, /etc/pam.d/greetd). Never stops the running display
# manager — that would end this session — so the switch happens on next boot.
set -euo pipefail
source "$DOTFILES/lib.sh"

# --- preconditions: refuse to switch to a half-configured greeter -----------
have noctalia-greeter-session || die "noctalia-greeter not installed; run ./install.sh packages"
grep -q noctalia-greeter-session /etc/greetd/config.toml 2>/dev/null \
    || die "/etc/greetd/config.toml does not launch Noctalia Greeter; run ./install.sh system"
grep -q '^-\?auth.*pam_gnome_keyring' /etc/pam.d/greetd 2>/dev/null \
    || die "/etc/pam.d/greetd does not unlock the keyring; run ./install.sh system"
ok "greetd config and keyring PAM hooks in place"

# --- greeter state (/var/lib/noctalia-greeter, greeter.toml, sync.toml) -----
sudo systemd-tmpfiles --create noctalia-greeter.conf
sudo noctalia-greeter-apply-appearance --setup-system
ok "greeter state initialised"

# Let this user's wallpaper/colour syncs through without an admin prompt.
# Narrow Polkit rule: only the packaged helper's constrained --sync mode.
sudo noctalia-greeter passwordless-sync enable "$USER"
ok "passwordless appearance sync enabled for $USER"

# --- display manager --------------------------------------------------------
link="$(readlink /etc/systemd/system/display-manager.service 2>/dev/null || true)"
current="${link##*/}"
if [[ $current == greetd.service ]]; then
    ok "greetd is already the display manager"
else
    [[ -n $current ]] && sudo systemctl disable "$current"
    sudo systemctl enable greetd.service
    ok "display manager: ${current:-none} → greetd (takes effect on reboot)"
    warn "If the login screen fails after reboot: Ctrl+Alt+F2, log in, then"
    warn "  sudo systemctl disable greetd && sudo systemctl enable ${current:-sddm.service} && reboot"
fi

# --- first sync so the login screen matches the desktop ---------------------
if pgrep -x noctalia >/dev/null; then
    bash "$DOTFILES/greeter-sync.sh" || warn "sync failed; run ./greeter-sync.sh from the desktop later"
else
    warn "Noctalia not running; after logging in, run ./greeter-sync.sh once"
fi
