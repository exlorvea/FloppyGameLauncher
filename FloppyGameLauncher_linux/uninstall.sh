#!/usr/bin/env bash
# Remove only the installed launcher, user service, completion files and managed startup lines.
set -euo pipefail
 
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

if [[ ${1:-} == --help && $# == 1 ]]; then
    printf 'Usage: bash ./uninstall.sh\nRemoves the launcher, user service, completion files and managed startup lines. Configuration is preserved. No sudo.\n'
    exit 0
fi
(( $# == 0 )) || die "Use --help for usage."
(( EUID != 0 )) || die "Run as your desktop user, not root."
for cmd in systemctl rm dirname mktemp cp mv; do
    command -v "$cmd" >/dev/null 2>&1 || die "Missing dependency: $cmd"
done
[[ ${HOME:-} == /* && -d "$HOME" ]] || die "Invalid HOME."
config="${XDG_CONFIG_HOME:-$HOME/.config}"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
bash_data="${BASH_COMPLETION_USER_DIR:-$data/bash-completion}"
[[ "$config" == /* ]] || die "XDG_CONFIG_HOME must be absolute."
[[ "$data" == /* && "$bash_data" == /* ]] || die "Completion directories must be absolute."
source_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
[[ -f "$source_dir/shell-completion-setup.sh" && -r "$source_dir/shell-completion-setup.sh" ]] || die "Missing shell-completion-setup.sh."
bash -n "$source_dir/shell-completion-setup.sh" || die "Invalid shell completion helper."
source "$source_dir/shell-completion-setup.sh"
program="$HOME/.local/bin/floppydisklinux"
unit="floppygamelauncher.service"
unit_path="$config/systemd/user/$unit"
bash_completion="$bash_data/completions/floppydisklinux.bash"
zsh_completion="$data/zsh/site-functions/_floppydisklinux"
for file in "$program" "$unit_path" "$bash_completion" "$zsh_completion"; do
    [[ ! -L "$file" && ( ! -e "$file" || -f "$file" ) ]] || die "Unexpected destination: $file"
done
systemctl --user show-environment >/dev/null || die "User systemd manager is unavailable."
fragment="$(systemctl --user show --property=FragmentPath --value "$unit" 2>/dev/null || true)"
[[ -z "$fragment" || "$fragment" == "$unit_path" ]] || die "Another unit exists at $fragment"

# Stop and disable the daemon before removing its files.
if [[ -f "$unit_path" || -n "$fragment" ]]; then
    systemctl --user disable --now "$unit"
fi
rm -f -- "$program" "$unit_path" "$bash_completion" "$zsh_completion"
systemctl --user daemon-reload
setup_shell_completion remove
printf 'FloppyGameLauncher uninstalled.\nConfiguration and existing journal entries preserved.\n'
