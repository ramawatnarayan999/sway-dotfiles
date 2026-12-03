# Minimal Sway Desktop

![Minimal Sway desktop screenshot](https://raw.githubusercontent.com/ramawatnarayan999/sway-dotfiles/main/assets/sway-preview.png)

![Minimal Sway configuration view](https://raw.githubusercontent.com/ramawatnarayan999/sway-dotfiles/main/assets/sway-config-preview.png)

A lightweight, keyboard-driven Sway setup with a near-black grayscale theme, compact window spacing and a deliberately small desktop surface.

The goal is a clean working environment, not a full desktop environment: Sway manages windows and workspaces; small helper scripts connect it to whichever desktop tools are available. There is no panel, system tray or bundled application suite.

## Design principles

- **Minimal by default:** no Waybar, tray, dock or extra desktop shell.
- **Dark and restrained:** near-black backgrounds, grayscale window states and a muted red urgent state.
- **Keyboard first, mouse friendly:** Vim-style or arrow-key navigation, with native mouse drag gestures for floating windows.
- **Portable where possible:** output modes are not fixed, touchpad rules use the device type, and helper scripts discover installed applications and command-line tools.
- **Local overrides stay local:** monitor names, scaling and unusual input rules belong in the Sway config's conf.d directory.
- **Conservative installation:** check first, ask before replacing files or installing optional packages, and back up replaced files.

## What's included

| Path | Role |
|---|---|
| config/sway/config | Main Sway settings, appearance, shortcuts and helper startup |
| config/sway/conf.d/ | Place for per-machine Sway overrides |
| config/foot/ | Optional Foot terminal appearance |
| config/wofi/ | Wofi launcher appearance and styling |
| config/mako/ | Minimal notification styling |
| config/cava/ | Silver/gray Cava visualizer configuration |
| profiles/laptop.conf.example | Example touchpad override |
| profiles/desktop.conf.example | Example multi-monitor layout |
| scripts/sway-action | Finds available launchers, terminals, file managers and desktop controls |
| scripts/sway-detect | Read-only report of outputs, input devices and available tools |
| scripts/sway-wallpaper | Wallpaper picker, rotation and restore |
| scripts/sway-screenshot | Region/full screenshots saved under the Pictures directory |
| scripts/sway-lock | Simple dark Swaylock screen |
| scripts/sway-idle | Locks before system sleep; does not add an idle timer |
| scripts/sway-polkit-agent | Starts an installed PolicyKit authentication agent |
| scripts/sway-settings | Launcher for the optional Wayland Control Center |
| applications/sway-settings.desktop | Adds Wayland Control Center to application search |
| setup.sh | Conservative Debian/Ubuntu-family installer and validator |

The Wayland Control Center is a separate Rust/GTK application. This repository installs its launcher and desktop entry, but it does not build or bundle the GUI binary. Build or install that application separately; set SWAY_SETTINGS_BIN to its executable path when it is not in one of the launcher's usual locations.

## Appearance and session behaviour

The default theme uses a near-black background, light gray text and restrained grayscale window borders. The base layout uses 2 px borders, 8 px inner gaps and 4 px outer gaps. These are starting values and can be changed in config/sway/config.

There is no panel or system tray. The desktop uses Sway's own workspaces and window controls, with Wofi, Foot, Mako and other utilities used when installed.

There is no automatic idle lock or automatic suspend policy in this configuration. The sway-idle helper runs Swayidle with a before-sleep action, so the screen is locked when the system is about to sleep. It does not create an idle countdown or decide when the machine suspends. Power-button, lid-close and battery policies remain the responsibility of the system's power manager.

Touchpad defaults apply to devices reported by Sway as type:touchpad. Systems without a touchpad simply have no matching device for those settings.

## Requirements

The installer supports Debian, Ubuntu, Linux Mint and Pop!_OS systems that use APT.

Core packages and commands:

- Sway and swaymsg
- Mako notifications
- Swayidle and Swaylock
- Grim and Slurp for screenshots
- wl-clipboard
- libnotify

Optional tools are not required for the base window manager. The helper scripts search for common alternatives at runtime:

| Function | Examples detected |
|---|---|
| Launcher | Wofi, Fuzzel, Bemenu, Rofi |
| Terminal | Foot, Kitty, Alacritty, WezTerm, Konsole, Xfce Terminal, xterm |
| File manager | Thunar, PCManFM, PCManFM-Qt, Nemo, Nautilus, Dolphin |
| Network | NetworkManager tools, ConnMan tools, iwd |
| Bluetooth | Blueman, GNOME Control Center, bluetoothctl |
| Audio | PulseAudio/PipeWire control apps and command-line tools |
| Brightness | brightnessctl, light |
| Media keys | playerctl |
| Logout menu | wlogout |

A detected command does not guarantee that its background service or a compatible device is present. For example, brightness controls need a backlight device; a desktop PC without one can still use the rest of the configuration.

## Install

Clone the repository and enter its directory. Replace the example repository URL with the actual URL where this project is hosted.

    git clone <repository-url>
    cd sway-dotfiles

Run the read-only check first:

    ./setup.sh --check

Install as your normal desktop user:

    ./setup.sh

Do not run the full installer with sudo. It writes configuration and helper scripts into the current user's XDG directories. It invokes sudo only when you approve an APT package installation.

### Installer options

| Command | Behaviour |
|---|---|
| ./setup.sh --check | Checks the distribution, required files, shell syntax, available commands and Sway config syntax. Does not install packages or replace user configuration. |
| ./setup.sh | Installs conservatively and asks before replacing existing files or installing recommended packages. |
| ./setup.sh --force | Skips per-file replacement prompts, but still creates backups. |
| ./setup.sh --help | Shows usage. |

The installer uses XDG_CONFIG_HOME, XDG_DATA_HOME and XDG_STATE_HOME when set; otherwise it uses the normal locations under the user's home directory. Helper scripts are installed in ~/.local/bin. Replaced files are backed up under the Sway dotfiles backup directory in XDG_STATE_HOME.

The installer does not explicitly enable services, change the display manager, restart Sway, log out or reboot. Package installation, when approved, is handled by APT and may run the package maintainer scripts supplied by the distribution.

If an existing file is kept at an installation prompt, it remains unchanged. Your live desktop may therefore differ from the repository defaults. Review the installed configuration before reloading Sway.

## Keyboard shortcuts

The default modifier is Super (the Windows key).

| Shortcut | Action |
|---|---|
| Super+Enter | Open the first available terminal |
| Super+D | Open the available application launcher |
| Super+E | Open the available file manager |
| Super+W | Open network controls |
| Super+Shift+B | Open Bluetooth controls |
| Super+Shift+A | Open audio controls |
| Super+Escape | Lock the session |
| Super+Shift+W | Open the wallpaper picker |
| Super+Shift+E | Open the logout menu, when wlogout is installed |
| Super+Shift+C | Reload Sway |
| Super+Q | Close the focused window |
| Super+F | Toggle fullscreen |
| Super+Shift+Space | Toggle floating mode |
| Super+Space | Toggle focus between tiling and floating |
| Super+Tab | Return to the previous workspace |
| Super+H/J/K/L or arrow keys | Focus a window |
| Super+Shift+H/J/K/L or Shift+arrow keys | Move a window |
| Super+B / Super+V | Split horizontally / vertically |
| Super+A | Focus the parent container |
| Super+Minus | Show the scratchpad |
| Super+Shift+Minus | Move the focused window to the scratchpad |
| Super+R | Enter resize mode |
| Super+1..9 / Super+0 | Switch to workspaces 1–10 |
| Super+Shift+1..9 / Super+Shift+0 | Move the focused window to workspaces 1–10 |
| Print | Select a region for a screenshot |
| Super+Shift+S | Capture the full output |

In resize mode, use H/J/K/L or the arrow keys. Press Enter or Escape to leave the mode.

Floating windows can be moved with Super + left mouse button and resized with Super + right mouse button. A tiled window must first be changed to floating with Super+Shift+Space.

Volume, microphone, media and brightness keys use available command-line backends. A shortcut may report that a function is unavailable when its optional tool, service or hardware is missing.

## Wallpapers and screenshots

The wallpaper helper looks in the user's XDG Pictures directory, falling back to ~/Pictures. Set SWAY_WALLPAPER_DIR to use a different directory.

    sway-wallpaper list
    sway-wallpaper next
    sway-wallpaper previous
    sway-wallpaper random
    sway-wallpaper restore
    sway-wallpaper set /path/to/image.jpg

The last selected wallpaper is recorded in the user's state directory and restored when Sway starts. If no saved image is available, the base config uses a plain near-black background.

Screenshots are saved in the Screenshots folder inside the XDG Pictures directory. The helper uses xdg-user-dir when available and otherwise falls back to ~/Pictures.

The screenshot keybindings call the helper through the current user's `$HOME/.local/bin` path at runtime, so they do not depend on a particular username or home-directory path. The helper itself uses XDG Pictures when available and otherwise falls back to `~/Pictures`.

## Machine-specific configuration

The shared config intentionally avoids fixed output names, resolutions, refresh rates and vendor-specific input identifiers. Sway uses the connected outputs' available modes unless a local override is supplied.

Put hardware-specific settings in:

    ${XDG_CONFIG_HOME:-$HOME/.config}/sway/conf.d/

The main config loads files ending in .conf from that directory. For example, copy an example profile and edit it to match the actual hardware:

    mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/sway/conf.d"
    cp profiles/laptop.conf.example "${XDG_CONFIG_HOME:-$HOME/.config}/sway/conf.d/laptop.conf"

The examples are inactive until copied and edited. The desktop example contains sample output names and modes; replace them with values reported by:

    swaymsg -t get_outputs

For a read-only overview of the current system and the tools available to the helper scripts, run:

    sway-detect

It reports information but does not change settings.

## Validate and customize

Validate the installed config before reloading:

    sway -C -c "${XDG_CONFIG_HOME:-$HOME/.config}/sway/config"

Then reload Sway with Super+Shift+C.

Change the font, gaps, borders and client colors in the main config. Keep display names, scaling, per-device input rules and other hardware-specific settings in conf.d so they do not become assumptions in the shared base.

## Known limitations

- This is a portable starting point, not automatic hardware configuration. Docks, unusual GPUs, multi-monitor layouts and specialised input devices may need local overrides.
- The installer is APT-specific and supports the distribution IDs listed above.
- Optional shortcuts depend on the relevant application, service and hardware being available.
- NetworkManager, Bluetooth, audio and power-management services are not enabled or reconfigured by the installer.
- The optional Wayland Control Center binary is not built or installed by setup.sh.

## How it was made

This project is **vibe-coded**: AI assistance was used to draft and refine parts of the Sway configuration, helper scripts and installer. The result is a practical personal project, not a claim of exhaustive testing across every distribution or device. Read the scripts and review the changes before installing, especially when using --force.

## License

No license file has been added yet. Until a license is chosen, ask the project owner before redistributing or adapting the project.
