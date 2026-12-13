# dotfiles

Bootstrap for a fresh CachyOS (niri + Noctalia) install.

## New machine

```sh
# repo is cloned over HTTPS because there's no SSH key yet
git clone https://github.com/<you>/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

If the repo is private, run `sudo pacman -S github-cli && gh auth login` first and clone with `gh repo clone`.

Run single steps by name: `./install.sh ssh`, `./install.sh packages apps`. Every step is idempotent.

| Step | What it does |
|---|---|
| `01-paru` | Installs paru (CachyOS repo, AUR fallback) |
| `02-packages` | Installs `packages/pacman.txt` + `packages/aur.txt` |
| `03-1password` | Imports 1Password's signing key, installs `1password` + `1password-cli` |
| `04-claude` | Native Claude Code installer |
| `05-dotfiles` | `stow --no-folding` every dir in `stow/` into `$HOME`, then copies the files listed in `configs/manifest` installs the fish plugins in `fish_plugins` with Fisher, and selects the Rose Pine theme in T3 Code; anything replaced is backed up to `~/.dotfiles-backup/` |
| `06-git-ssh` | Prompts for git name/email, enables `ssh-agent.socket`, generates `~/.ssh/id_ed25519`, `gh auth login`, uploads the key, pins GitHub host keys |
| `07-default-apps` | Sets Firefox as browser, Zed for text files |
| `08-system` | Copies `system/etc/**` into `/etc` as root (backs up originals), reloads sysctl/udev/systemd as needed, enables units in `system/services.txt`, adds you to the groups in `system/groups.txt` |
| `09-greeter` | Switches the login screen from SDDM to greetd + Noctalia Greeter (on next reboot), initialises greeter state, allows passwordless appearance sync for you, and runs a first sync |

## Layout

- `stow/<pkg>/` mirrors `$HOME`. To track a new config: move it into `stow/<pkg>/…` at the same relative path, then `./install.sh dotfiles`.
- `configs/` holds files that are **copied** rather than linked, because their apps rewrite them (Claude Code settings, Noctalia's GUI settings: theme, wallpaper, favourites). `configs/manifest` lists where each goes. After changing those settings in the app, run `./capture.sh` and commit.
- `~/.gitconfig` is **not** tracked: it holds your identity + anything `gh`/`git config --global` writes, and includes `~/.config/git/shared.gitconfig`.
- `system/etc/` mirrors `/etc`. Add a file at its target path (e.g. `system/etc/sysctl.d/99-local.conf`), then `./install.sh system`. Prefer `*.d/` drop-ins over replacing whole package-owned files so package updates don't conflict. Files under `sudoers.d/` are checked with `visudo` before install.
- `greeter-sync.sh` copies the desktop's wallpaper, colours and monitor layout to the login screen. Noctalia does this automatically on every change (`[shell.greeter_sync] auto_sync`); run the script after a fresh install or if the login screen looks stale.
- `mimeapps.list` is not tracked: `xdg-mime` replaces it on write, so `07-default-apps.sh` generates it instead.

## Manual steps after install

1. Open 1Password, sign in, enable system auth / CLI integration and the Firefox extension.
2. Run `claude` and `codex` and log in to each.
3. Switch this repo's remote to SSH: `git remote set-url origin git@github.com:<you>/dotfiles.git`
