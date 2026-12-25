#!/usr/bin/env bash
# Install or update FloppyGameLauncher for the current desktop user.
set -euo pipefail

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

if [[ ${1:-} == --help && $# == 1 ]]; then
    printf 'Usage: bash ./install.sh\nInstalls or updates the launcher and enables its user service.\nExisting configuration and approved targets are preserved. No sudo.\n'
    exit 0
fi
(( $# == 0 )) || die "Use --help for usage."
(( EUID != 0 )) || die "Run as your desktop user, not root."

# Check dependencies before changing anything.
for cmd in bash cat lsblk findmnt udevadm udisksctl xdg-open realpath head timeout flock stdbuf systemctl systemd-run journalctl install dirname mktemp cp rm rmdir; do
    command -v "$cmd" >/dev/null 2>&1 || die "Missing dependency: $cmd"
done
[[ ${HOME:-} == /* && -d "$HOME" ]] || die "Invalid HOME."
config="${XDG_CONFIG_HOME:-$HOME/.config}"
runtime="${XDG_RUNTIME_DIR:-}"
[[ "$config" == /* ]] || die "XDG_CONFIG_HOME must be absolute."
[[ "$runtime" == /* && -d "$runtime" && -O "$runtime" ]] || die "No valid XDG_RUNTIME_DIR."

# The launcher uses systemd-run --expand-environment=no (systemd 254+).
systemd_version="$(systemd-run --version)"
read -r _ major _ <<< "$systemd_version"
[[ "$major" =~ ^[0-9]+$ ]] && (( major >= 254 )) || die "systemd 254 or later is required."
systemctl --user show-environment >/dev/null || die "User systemd manager is unavailable."
systemctl --user is-active --quiet graphical-session.target || die "Run from an active graphical user session."

source_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
program="$HOME/.local/bin/floppydisklinux"
unit="floppygamelauncher.service"
unit_path="$config/systemd/user/$unit"
for file in "$source_dir/floppydisklinux" "$source_dir/$unit"; do
    [[ -f "$file" && -r "$file" ]] || die "Missing installation file: $file"
done
bash -n "$source_dir/floppydisklinux" || die "Invalid launcher script."
for file in "$program" "$unit_path"; do
    [[ ! -L "$file" && ( ! -e "$file" || -f "$file" ) ]] || die "Unexpected destination: $file"
done

# Do not replace a unit belonging to another installation.
fragment="$(systemctl --user show --property=FragmentPath --value "$unit" 2>/dev/null || true)"
[[ -z "$fragment" || "$fragment" == "$unit_path" ]] || die "Another unit exists at $fragment"
old_enabled="$(systemctl --user is-enabled "$unit" 2>/dev/null || true)"
case "$old_enabled" in
    enabled|disabled|not-found|"") ;;
    *) die "Unsupported existing service state: $old_enabled" ;;
esac
old_active=0
if systemctl --user is-active --quiet "$unit"; then old_active=1; fi

# Keep copies so a synchronous update failure can restore the old files.
backup="$(mktemp -d "$runtime/fgl-install.XXXXXX")"
changed=0
finish() {
    local rc=$? failed=0
    trap - EXIT INT TERM
    if (( rc != 0 && changed )); then
        printf 'Installation failed; restoring previous files and service state.\n' >&2
        systemctl --user stop "$unit" >/dev/null 2>&1 || true
        if [[ "$old_enabled" != enabled && -f "$unit_path" ]]; then
            systemctl --user disable "$unit" >/dev/null 2>&1 || failed=1
        fi
        if [[ -f "$backup/program" ]]; then
            cp -p -- "$backup/program" "$program" || failed=1
        else
            rm -f -- "$program" || failed=1
        fi
        if [[ -f "$backup/unit" ]]; then
            cp -p -- "$backup/unit" "$unit_path" || failed=1
        else
            rm -f -- "$unit_path" || failed=1
        fi
        systemctl --user daemon-reload || failed=1
        if [[ "$old_enabled" == enabled ]]; then
            systemctl --user enable "$unit" || failed=1
        fi
        if (( old_active )); then systemctl --user start "$unit" || failed=1; fi
    fi
    if (( failed )); then
        printf 'Rollback incomplete. Backup retained at %s\n' "$backup" >&2
    else
        rm -f -- "$backup/program" "$backup/unit"
        rmdir -- "$backup"
    fi
    exit "$rc"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
[[ ! -f "$program" ]] || cp -p -- "$program" "$backup/program"
[[ ! -f "$unit_path" ]] || cp -p -- "$unit_path" "$backup/unit"

# Stop the old managed daemon before replacing the launcher.
changed=1
if (( old_active )) || [[ -n "$fragment" ]]; then
    systemctl --user stop "$unit"
fi
# A manually started daemon must be stopped by its owner first.
umask 077
exec 7>"$runtime/floppygamelauncher-daemon.lock"
flock -n 7 || die "Another daemon is running. Stop it and retry."
exec 7>&-

install -Dm755 -- "$source_dir/floppydisklinux" "$program"
install -Dm644 -- "$source_dir/$unit" "$unit_path"
systemctl --user daemon-reload
systemctl --user enable --now "$unit"
systemctl --user is-active --quiet "$unit" || die "The service did not start."

printf '\nInstalled: '
"$program" --version
printf 'User service enabled and started. Existing configuration preserved.\n'
printf 'Launcher: %s\nView logs: %s --log\n' "$program" "$program"
