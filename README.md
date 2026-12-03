# Minimal Sway Dotfiles

A small, dark-first Sway environment for Debian and Ubuntu. No bar, no tray, no forced theme framework, no automatic idle lock, and no hard-coded username or home directory.

## What's included

- Sway: compact gaps, grayscale window colors, practical keyboard-driven navigation, screenshots, audio/media/brightness keys.
- Foot: quiet dark terminal palette.
- Wofi: minimal application launcher.
- Mako: compact notifications.
- Scripts: wallpaper picker, color-only lockscreen, lock-before-sleep idle helper, and optional PolicyKit agent detection.
- `setup.sh`: Debian/Ubuntu installer with package prompts, backups, and conservative overwrite behavior.

## Install

Clone or download this repository, then:

```sh
cd sway-dotfiles
chmod +x setup.sh
./setup.sh
```

The installer:
1. Detects Debian/Ubuntu and checks for required tools.
2. Asks before installing packages with APT.
3. Backs up any existing destination file before replacing it.
4. Does not overwrite existing files unless you explicitly confirm.
5. Never deletes your old configuration or personal files.

Use `./setup.sh --check` to run dependency and syntax checks without installing packages or copying configuration. Use `./setup.sh --force` only when you intentionally want to replace existing files; it still backs them up first.

## Publish to GitHub

Create an empty repository on GitHub (choose public or private), then from this folder:

```sh
git init -b main
git add .
git commit -m "Add minimal Sway dotfiles"
git remote add origin https://github.com/YOUR-USERNAME/sway-dotfiles.git
git push -u origin main
```

## Keybindings

| Shortcut | Action |
|---|---|
| `Super+Enter` | Foot terminal |
| `Super+D` | Wofi app launcher |
| `Super+E` | File manager |
| `Super+W` | NetworkManager TUI |
| `Super+Shift+B` | Bluetooth manager |
| `Super+Shift+A` | Audio mixer |
| `Super+Escape` | Lock screen |
| `Super+Shift+W` | Wallpaper picker |
| `Super+Shift+E` | Logout menu |
| `Super+Shift+C` | Reload Sway |
| `Super+R` | Resize mode |
| `Print` | Select screenshot region |
| `Super+Print` | Full screenshot |
| `Super+1..0` | Switch workspaces 1–10 |
| `Super+Shift+1..0` | Move window to workspace |

## Dependencies

The installer offers a sensible Debian/Ubuntu package set. Optional integrations (Bluetooth, audio mixer, logout menu, file manager) work when their commands are installed. The config does not install or enable system services automatically.

## Personalization

- Put wallpaper images in `~/Pictures`; use `Super+Shift+W` to choose one.
- Wallpaper state is stored under `$XDG_STATE_HOME/sway-wallpaper` or `~/.local/state/sway-wallpaper`.
- Add personal Sway snippets to `~/.config/sway/config.d/` and include them from your config if desired.
- Edit the config and reload with `Super+Shift+C`.

## Safety

- The installer creates timestamped backups under `$XDG_STATE_HOME/sway-dotfiles/backups` (or `~/.local/state/sway-dotfiles/backups`).
- Existing files are skipped by default; replacement requires an explicit prompt. `--force` still backs up each destination before replacing it.
- No user name, absolute home path, machine-specific monitor name, or personal wallpaper is committed.
- No packages are installed without approval. No services are enabled. Existing user files are never deleted; newly created invalid config files are removed during rollback if validation fails.
- The default lock screen uses a solid background, so it doesn't depend on a personal image.
- There is no automatic idle lock or suspend policy. The lock helper only runs before system sleep.
