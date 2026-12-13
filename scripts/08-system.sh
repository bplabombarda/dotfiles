#!/usr/bin/env bash
# System config under /etc. Files in system/etc/ mirror their target path
# (system/etc/sysctl.d/99-foo.conf → /etc/sysctl.d/99-foo.conf). They are copied,
# owned by root, mode 644 (755 if executable in git, 440 for sudoers.d).
# Replaced originals are saved to ~/.dotfiles-backup/system-<timestamp>/.
# Prefer drop-in dirs (*.d/) over replacing whole package files.
set -euo pipefail
source "$DOTFILES/lib.sh"

src="$DOTFILES/system"
backup="$HOME/.dotfiles-backup/system-$(date +%Y%m%d-%H%M%S)"
changed=()

mapfile -d '' files < <(find "$src/etc" -type f ! -name .gitkeep -print0 2>/dev/null)
mapfile -t units < <(read_list "$src/services.txt")
mapfile -t groups < <(read_list "$src/groups.txt")
if (( ${#files[@]} == 0 && ${#units[@]} == 0 && ${#groups[@]} == 0 )); then
    ok "nothing in system/ yet"; exit 0
fi
sudo -v

for f in "${files[@]}"; do
    rel="${f#"$src/"}"          # etc/…
    dest="/$rel"

    mode=644
    [[ -x $f ]] && mode=755
    [[ $rel == etc/sudoers.d/* ]] && mode=440

    if sudo test -e "$dest" && sudo cmp -s "$f" "$dest"; then
        ok "$dest up to date"; continue
    fi

    # Stage as root first so sudoers files can be validated with real owner/mode.
    tmp="$(sudo mktemp)"
    sudo install -o root -g root -m "$mode" "$f" "$tmp"
    if [[ $rel == etc/sudoers.d/* ]] && ! sudo visudo -cqf "$tmp"; then
        sudo rm -f "$tmp"; die "$rel failed visudo check — not installed"
    fi

    if sudo test -e "$dest"; then
        mkdir -p "$backup/$(dirname "$rel")"
        sudo cp -a "$dest" "$backup/$rel"
        sudo chown "$USER:" "$backup/$rel"
        warn "backed up $dest"
    fi
    sudo mkdir -p "$(dirname "$dest")"
    sudo mv "$tmp" "$dest"
    ok "installed $dest"
    changed+=("$rel")
done

# Apply what we can without a reboot.
for rel in "${changed[@]}"; do
    case $rel in
        etc/sysctl.d/*)            sudo sysctl --system >/dev/null && ok "sysctl reloaded" ;;
        etc/udev/rules.d/*)        sudo udevadm control --reload && ok "udev rules reloaded" ;;
        etc/systemd/*)             sudo systemctl daemon-reload && ok "systemd reloaded" ;;
        etc/mkinitcpio.conf*)      warn "mkinitcpio config changed — run: sudo mkinitcpio -P" ;;
    esac
done

# Let systemd-resolved own resolv.conf; NetworkManager writes a plain file otherwise,
# which breaks Tailscale MagicDNS.
stub=/run/systemd/resolve/stub-resolv.conf
if [[ $(readlink /etc/resolv.conf) == "$stub" ]]; then
    ok "/etc/resolv.conf already linked to systemd-resolved"
else
    sudo ln -sf "$stub" /etc/resolv.conf
    ok "linked /etc/resolv.conf to systemd-resolved"
fi

for u in "${units[@]}"; do
    if systemctl is-enabled --quiet "$u" 2>/dev/null; then
        ok "$u already enabled"
    else
        sudo systemctl enable --now "$u"
        ok "enabled $u"
    fi
done

for g in "${groups[@]}"; do
    if ! getent group "$g" >/dev/null; then
        warn "group $g does not exist (package not installed?), skipped"
    elif id -nG "$USER" | tr ' ' '\n' | grep -qx "$g"; then
        ok "$USER already in $g"
    else
        sudo usermod -aG "$g" "$USER"
        ok "added $USER to $g (log out and back in for it to apply)"
    fi
done

[[ -d $backup ]] && warn "originals saved in $backup" || true
