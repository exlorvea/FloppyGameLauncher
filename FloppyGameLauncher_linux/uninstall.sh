#!/usr/bin/env bash
# Remove only the installed launcher and user service.
set -euo pipefail

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

if [[ ${1:-} == --help && $# == 1 ]]; then
    printf 'Usage: bash ./uninstall.sh\nRemoves the launcher and its user service. Configuration is preserved. No sudo.\n'
    exit 0
fi
(( $# == 0 )) || die "Use --help for usage."
(( EUID != 0 )) || die "Run as your desktop user, not root."
for cmd in systemctl rm; do
    command -v "$cmd" >/dev/null 2>&1 || die "Missing dependency: $cmd"
done
[[ ${HOME:-} == /* && -d "$HOME" ]] || die "Invalid HOME."
config="${XDG_CONFIG_HOME:-$HOME/.config}"
[[ "$config" == /* ]] || die "XDG_CONFIG_HOME must be absolute."
program="$HOME/.local/bin/floppydisklinux"
unit="floppygamelauncher.service"
unit_path="$config/systemd/user/$unit"
for file in "$program" "$unit_path"; do
    [[ ! -L "$file" && ( ! -e "$file" || -f "$file" ) ]] || die "Unexpected destination: $file"
done
systemctl --user show-environment >/dev/null || die "User systemd manager is unavailable."
fragment="$(systemctl --user show --property=FragmentPath --value "$unit" 2>/dev/null || true)"
[[ -z "$fragment" || "$fragment" == "$unit_path" ]] || die "Another unit exists at $fragment"

# Stop and disable the daemon before removing its files.
if [[ -f "$unit_path" || -n "$fragment" ]]; then
    systemctl --user disable --now "$unit"
fi
rm -f -- "$program" "$unit_path"
systemctl --user daemon-reload
printf 'FloppyGameLauncher uninstalled.\nConfiguration and existing journal entries preserved.\n'
