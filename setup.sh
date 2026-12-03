#!/usr/bin/env bash
# Safe Debian/Ubuntu installer for these Sway dotfiles.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
MODE="install"
FORCE=0
case "${1:-}" in
    --check) MODE=check ;;
    --force) FORCE=1 ;;
    --help|-h)
        echo "Usage: ./setup.sh [--check|--force]"
        echo "  default   install conservatively; ask before package installs or replacing files"
        echo "  --check   validate templates and report missing commands; change nothing"
        echo "  --force   back up then replace existing dotfiles without per-file prompts"
        exit 0 ;;
    "") ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
esac

say() { printf '\n[ sway-dotfiles ] %s\n' "$*"; }
validate_sway() {
    local config="$1" temp_runtime status
    # A headless backend lets sway -C validate syntax without needing an active desktop session.
    temp_runtime="$(mktemp -d)"
    chmod 700 "$temp_runtime"
    if WLR_BACKENDS=headless XDG_RUNTIME_DIR="$temp_runtime" sway -C -c "$config"; then
        status=0
    else
        status=$?
    fi
    rm -rf -- "$temp_runtime"
    return "$status"
}
ask_yes() {
    local prompt="$1" answer
    read -r -p "$prompt [y/N] " answer || true
    [[ "$answer" =~ ^([yY]|[yY][eE][sS])$ ]]
}
have() { command -v "$1" >/dev/null 2>&1; }

if [[ ! -r /etc/os-release ]]; then
    echo "Cannot identify Linux distribution (/etc/os-release missing)." >&2
    exit 1
fi
# shellcheck disable=SC1091
. /etc/os-release
case "${ID:-}" in
    debian|ubuntu|linuxmint|pop) ;;
    *) echo "This installer supports Debian and Ubuntu (and Ubuntu derivatives). Detected: ${PRETTY_NAME:-unknown}" >&2; exit 1 ;;
esac

HOME_DIR="${HOME:?HOME is not set}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME_DIR/.config}"
BIN_HOME="${HOME_DIR}/.local/bin"
STATE_HOME="${XDG_STATE_HOME:-$HOME_DIR/.local/state}"
BACKUP_DIR="$STATE_HOME/sway-dotfiles/backups/$(date +%Y%m%d-%H%M%S)"

CORE_PACKAGES=(sway foot wofi mako-notifier swayidle swaylock grim slurp wl-clipboard network-manager)
OPTIONAL_PACKAGES=(thunar blueman pavucontrol wlogout playerctl brightnessctl)
CORE_COMMANDS=(sway swaymsg foot wofi mako swayidle swaylock grim slurp wl-copy nmcli)
OPTIONAL_COMMANDS=(thunar blueman-manager pavucontrol wlogout playerctl brightnessctl)

missing_commands=()
for cmd in "${CORE_COMMANDS[@]}"; do have "$cmd" || missing_commands+=("$cmd"); done

if [[ "$MODE" == check ]]; then
    say "Read-only check for ${PRETTY_NAME:-$ID}"
    printf 'Missing core commands:'
    if (("${#missing_commands[@]}" == 0)); then echo " none"; else printf ' %s' "${missing_commands[@]}"; echo; fi
    for f in "$SCRIPT_DIR/config/sway/config" "$SCRIPT_DIR/scripts/sway-wallpaper" "$SCRIPT_DIR/scripts/sway-lock" "$SCRIPT_DIR/scripts/sway-idle" "$SCRIPT_DIR/scripts/sway-polkit-agent"; do
        [[ -r "$f" ]] || { echo "Missing repository file: $f" >&2; exit 1; }
    done
    for f in "$SCRIPT_DIR"/scripts/*; do bash -n "$f" 2>/dev/null || { echo "Shell syntax failed: $f" >&2; exit 1; }; done
    if have sway; then
        validate_sway "$SCRIPT_DIR/config/sway/config"
    else
        echo "Sway config validation skipped (sway not installed)."
    fi
    echo "Check complete. No packages, config files, services or user data were changed."
    exit 0
fi

say "Detected: ${PRETTY_NAME:-$ID}"
if (("${#missing_commands[@]}" > 0)); then
    printf 'Missing core commands: %s\n' "${missing_commands[*]}"
    if ask_yes "Install core packages with APT?"; then
        if ! have apt-get; then echo "APT is unavailable." >&2; exit 1; fi
        if have sudo; then
            sudo apt-get update
            sudo apt-get install --no-install-recommends "${CORE_PACKAGES[@]}"
        elif [[ "$EUID" -eq 0 ]]; then
            apt-get update
            apt-get install --no-install-recommends "${CORE_PACKAGES[@]}"
        else
            echo "Install requires sudo or root; no package changes were made." >&2
            exit 1
        fi
    else
        say "Skipping package installation; continuing with dotfiles only."
    fi
fi

optional_missing=()
for cmd in "${OPTIONAL_COMMANDS[@]}"; do have "$cmd" || optional_missing+=("$cmd"); done
if (("${#optional_missing[@]}" > 0)) && ask_yes "Install optional desktop tools (file manager, Bluetooth, audio, logout, media, brightness)?"; then
    available_optional=()
    for package in "${OPTIONAL_PACKAGES[@]}"; do
        if apt-cache show "$package" >/dev/null 2>&1; then available_optional+=("$package"); fi
    done
    if ((${#available_optional[@]} == 0)); then
        echo "No optional package names are available in the configured repositories."
    elif have sudo; then sudo apt-get install --no-install-recommends "${available_optional[@]}"
    elif [[ "$EUID" -eq 0 ]]; then apt-get install --no-install-recommends "${available_optional[@]}"
    else echo "No sudo/root; skipping optional packages."; fi
fi

CONFIG_BACKUP=""
CONFIG_WAS_CREATED=0
install_file() {
    local source="$1" destination="$2" replace=0
    if [[ -e "$destination" ]]; then
        if (( FORCE )); then
            replace=1
        elif ask_yes "Replace existing $destination? A backup will be made first."; then
            replace=1
        else
            say "Keeping existing $destination"
            return 0
        fi
    fi
    if (( replace )); then
        mkdir -p "$BACKUP_DIR$(dirname -- "$destination")"
        cp -a -- "$destination" "$BACKUP_DIR$destination"
        if [[ "$destination" == "$CONFIG_HOME/sway/config" ]]; then
            CONFIG_BACKUP="$BACKUP_DIR$destination"
        fi
        say "Backed up: $destination"
    fi
    mkdir -p "$(dirname -- "$destination")"
    install -m 0644 -- "$source" "$destination"
    if [[ "$destination" == "$CONFIG_HOME/sway/config" && ! -e "$CONFIG_BACKUP" ]]; then
        CONFIG_WAS_CREATED=1
    fi
    case "$destination" in
        "$BIN_HOME"/*) chmod 0755 "$destination" ;;
    esac
    say "Installed: $destination"
}

install_file "$SCRIPT_DIR/config/sway/config" "$CONFIG_HOME/sway/config"
install_file "$SCRIPT_DIR/config/foot/foot.ini" "$CONFIG_HOME/foot/foot.ini"
install_file "$SCRIPT_DIR/config/wofi/config" "$CONFIG_HOME/wofi/config"
install_file "$SCRIPT_DIR/config/wofi/style.css" "$CONFIG_HOME/wofi/style.css"
install_file "$SCRIPT_DIR/config/mako/config" "$CONFIG_HOME/mako/config"

for script in sway-wallpaper sway-lock sway-idle sway-polkit-agent; do
    install_file "$SCRIPT_DIR/scripts/$script" "$BIN_HOME/$script"
done

if have sway; then
    say "Validating installed Sway config"
    if ! validate_sway "$CONFIG_HOME/sway/config"; then
        echo "Sway validation failed; rolling back the main config." >&2
        if [[ -n "$CONFIG_BACKUP" && -f "$CONFIG_BACKUP" ]]; then
            cp -a -- "$CONFIG_BACKUP" "$CONFIG_HOME/sway/config"
            echo "Restored previous config from: $CONFIG_BACKUP" >&2
        elif (( CONFIG_WAS_CREATED )); then
            rm -f -- "$CONFIG_HOME/sway/config"
            echo "Removed the newly created invalid config; no previous config existed." >&2
        fi
        echo "Other backups, if any, are in: $BACKUP_DIR" >&2
        exit 1
    fi
fi

say "Installation finished."
echo "Backup directory (if any files were replaced): $BACKUP_DIR"
echo "Review $CONFIG_HOME/sway/config before reloading Sway."
echo "No services were enabled, no session was restarted, and no files were deleted."
