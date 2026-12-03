# Minimal Sway Dotfiles

A compact, dark Sway setup for people who prefer keyboard-driven window management and a quiet desktop. The configuration uses a grayscale palette, small gaps, Foot, Wofi and Mako. It deliberately leaves out a desktop panel and system tray.

The setup script targets Debian and Ubuntu. The files are written to be reusable across machines: they do not contain a particular user's home path, wallpaper, monitor name or network address.

## The look and feel

The default appearance is dark charcoal with soft grayscale window borders and restrained highlights. Foot uses a matching terminal palette, Wofi has a centered launcher, and Mako uses compact notifications.

There is no Waybar configuration in this repository. Sway runs without a panel or tray by default. You can add your own later without changing the rest of the setup.

## What's included

| Path | Purpose |
|---|---|
| `config/sway/config` | Sway appearance, gaps, input defaults, window navigation, workspaces, screenshots and media keys |
| `config/foot/foot.ini` | Foot terminal appearance |
| `config/wofi/config` | Wofi launcher behavior |
| `config/wofi/style.css` | Wofi colors, spacing and corner styling |
| `config/mako/config` | Notification appearance and timeout |
| `scripts/sway-wallpaper` | Wallpaper picker and next, previous, random and restore commands |
| `scripts/sway-lock` | Simple, image-independent Swaylock screen |
| `scripts/sway-idle` | Keeps a lock-before-system-sleep hook; it does not add an idle timeout |
| `scripts/sway-polkit-agent` | Starts an available PolicyKit authentication agent |
| `setup.sh` | Dependency check, optional package installation, backup and dotfile installation |

## Requirements

The setup script is intended for Debian and Ubuntu systems using APT. It also accepts Linux Mint and Pop!_OS.

The core environment uses:

- Sway and `swaymsg`
- Foot
- Wofi
- Mako
- Swayidle and Swaylock
- Grim and Slurp for screenshots
- wl-clipboard
- NetworkManager tools (`nmcli` and `nmtui`)

The setup script checks for the core commands and offers to install their APT packages if some are missing.

Some keybindings use optional applications:

| Application | Used for |
|---|---|
| Thunar | File manager (`Super+E`) |
| Blueman | Bluetooth manager (`Super+Shift+B`) |
| Pavucontrol | Audio mixer (`Super+Shift+A`) |
| Wlogout | Logout menu (`Super+Shift+E`) |
| Playerctl | Media playback keys |
| Brightnessctl | Laptop brightness keys |
| A PolicyKit agent | Authentication prompts for privileged desktop actions |

The installer offers these optional tools separately. You can decline them; the related shortcuts will need the corresponding commands to be installed before they work.

## Installation

Clone the repository:

```sh
git clone https://github.com/OWNER/sway-dotfiles.git
cd sway-dotfiles
```

Run the read-only check first:

```sh
./setup.sh --check
```

Then run the installer:

```sh
./setup.sh
```

Run the installer as your normal desktop user. It uses `sudo` only when you approve an APT package installation. Do not run the whole script with `sudo`, because that would target root's home directory.

### Installer options

| Command | Behavior |
|---|---|
| `./setup.sh --check` | Checks supported distribution, required files, script syntax and Sway config syntax. Does not install or copy anything. |
| `./setup.sh` | Installs files conservatively. Existing destinations are kept unless you approve replacing them. |
| `./setup.sh --force` | Replaces the destination files without asking one by one. Existing files are backed up first. |
| `./setup.sh --help` | Shows available options. |

The installer places configuration under `$XDG_CONFIG_HOME` (or `~/.config`) and helper scripts under `~/.local/bin`. It validates the installed Sway config before reporting success.

Backups are stored under:

```text
$XDG_STATE_HOME/sway-dotfiles/backups/
```

When `XDG_STATE_HOME` is not set, the installer uses `~/.local/state/sway-dotfiles/backups/`.

If validation fails after installation, the installer restores the previous Sway config from its backup. When no previous Sway config existed, it removes the newly created invalid config. Other installed files are not automatically rolled back; their backups remain available.

The installer does not enable system services, change the display manager, start or restart your Sway session, or delete existing personal files.

## Keyboard shortcuts

The default modifier is Super (the Windows key).

| Shortcut | Action |
|---|---|
| `Super+Enter` | Open Foot |
| `Super+D` | Open Wofi application launcher |
| `Super+E` | Open Thunar |
| `Super+W` | Open NetworkManager TUI in Foot |
| `Super+Shift+B` | Open Blueman |
| `Super+Shift+A` | Open Pavucontrol |
| `Super+Escape` | Lock the session |
| `Super+Shift+W` | Open wallpaper picker |
| `Super+Shift+E` | Open Wlogout |
| `Super+Shift+C` | Reload Sway |
| `Super+Shift+Q` | Close the focused window |
| `Super+F` | Toggle fullscreen |
| `Super+Shift+Space` | Toggle floating |
| `Super+Space` | Toggle focus between tiling and floating containers |
| `Super+Tab` | Return to the previous workspace |
| `Super+H/J/K/L` or arrow keys | Focus a window in that direction |
| `Super+Shift+H/J/K/L` or Shift+arrow keys | Move the focused window |
| `Super+B` | Split horizontally |
| `Super+V` | Split vertically |
| `Super+A` | Focus the parent container |
| `Super+Minus` | Show the scratchpad |
| `Super+Shift+Minus` | Move the focused window to the scratchpad |
| `Super+R` | Enter resize mode |
| `Super+1..9`, `Super+0` | Switch to workspaces 1–10 |
| `Super+Shift+1..9`, `Super+Shift+0` | Move the focused window to workspaces 1–10 |
| `Print` | Select a region for a screenshot |
| `Super+Print` | Capture the whole screen |

The resize mode accepts H/J/K/L or arrow keys. Press Enter or Escape to return to the default mode.

Media keys control PipeWire volume and playback, and the laptop brightness keys use Brightnessctl. Those shortcuts depend on the relevant tools and hardware being available.

## Wallpapers and locking

Put your own images in `~/Pictures`. Press `Super+Shift+W` to open the Wofi wallpaper picker. The script also supports:

```sh
sway-wallpaper list
sway-wallpaper next
sway-wallpaper previous
sway-wallpaper random
sway-wallpaper restore
sway-wallpaper set /path/to/image.jpg
```

You can point the picker at another image directory with `SWAY_WALLPAPER_DIR`. The current selection is stored under `$XDG_STATE_HOME/sway-wallpaper`, or `~/.local/state/sway-wallpaper` when that variable is not set.

The lock screen uses a solid dark background, so it does not depend on a personal image. Swayidle is configured to invoke the lock helper before system sleep. There is no automatic idle timeout and no automatic idle lock.

## Personalizing the config

The main file is `~/.config/sway/config`. Common settings to change:

- `$term`, `$menu` and `$files` select your terminal, launcher and file manager.
- `font` controls the Sway title font.
- `gaps inner` and `gaps outer` control window spacing.
- The `client.*` lines set focused, unfocused and urgent window colors.
- The touchpad block sets tap-to-click and disable-while-typing defaults.

Check a modified config before reloading:

```sh
sway -C -c ~/.config/sway/config
```

Then reload with `Super+Shift+C`.

## Known limitations

- This is a starting configuration. Hardware-specific settings, display layouts and application choices vary by machine.
- The config assumes the listed command names are available. Optional application shortcuts will not work until their applications are installed.
- The PolicyKit helper starts the first supported agent it finds. A desktop without an available agent will not show graphical authentication prompts.
- The setup script installs files one at a time. If you decline replacing an existing file, that file stays as it is, so the resulting setup can be a mix of repository defaults and your existing settings.
- The project does not provide a bar, tray, display manager, login session, Bluetooth daemon configuration or NetworkManager service configuration.

## How this project was made

This repository is **vibe-coded**. AI assistance was used to draft the Sway configuration, helper scripts and installer, followed by manual review and testing on a Debian-based Sway setup. The current version has been checked for shell syntax and Sway configuration syntax, and the installer has been exercised in a temporary home directory.

That testing does not cover every Debian or Ubuntu release, hardware combination or desktop setup. Read the scripts and config before running them, especially when using `--force`. Issues and corrections are welcome.

## License

No license has been added yet. Ask the repository owner before redistributing or adapting the files for another project.
