#!/usr/bin/env bash
# Install or update FloppyGameLauncher for the current desktop user.
set -euo pipefail

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

if [[ ${1:-} == --help && $# == 1 ]]; then
    printf 'Usage: bash ./install.sh [--no-completion-setup]\nInstalls or updates the launcher and enables its user service.\nEnables shell completion by default; skip startup-file changes with --no-completion-setup.\nExisting configuration and approved targets are preserved. No sudo.\n'
    exit 0
fi
completion_setup=1
if [[ ${1:-} == --no-completion-setup && $# == 1 ]]; then
    completion_setup=0
else
    (( $# == 0 )) || die "Use --help for usage."
fi
(( EUID != 0 )) || die "Run as your desktop user, not root."

# Check dependencies before changing anything.
for cmd in bash cat lsblk findmnt udevadm udisksctl xdg-open realpath head timeout flock stdbuf systemctl systemd-run journalctl install dirname mktemp cp rm rmdir mv mkdir ln stat; do
    command -v "$cmd" >/dev/null 2>&1 || die "Missing dependency: $cmd"
done
[[ ${HOME:-} == /* && -d "$HOME" ]] || die "Invalid HOME."
config="${XDG_CONFIG_HOME:-$HOME/.config}"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
bash_data="${BASH_COMPLETION_USER_DIR:-$data/bash-completion}"
runtime="${XDG_RUNTIME_DIR:-}"
[[ "$config" == /* ]] || die "XDG_CONFIG_HOME must be absolute."
[[ "$data" == /* && "$bash_data" == /* ]] || die "Completion directories must be absolute."
[[ "$runtime" == /* && -d "$runtime" && -O "$runtime" ]] || die "No valid XDG_RUNTIME_DIR."

# The launcher uses systemd-run --expand-environment=no (systemd 254+).
systemd_version="$(systemd-run --version)"
read -r _ major _ <<< "$systemd_version"
[[ "$major" =~ ^[0-9]+$ ]] && (( major >= 254 )) || die "systemd 254 or later is required."
systemctl --user show-environment >/dev/null || die "User systemd manager is unavailable."
systemctl --user is-active --quiet graphical-session.target || die "Run from an active graphical user session."

source_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
[[ -f "$source_dir/shell-completion-setup.sh" && -r "$source_dir/shell-completion-setup.sh" ]] || die "Missing shell-completion-setup.sh."
bash -n "$source_dir/shell-completion-setup.sh" || die "Invalid shell completion helper."
source "$source_dir/shell-completion-setup.sh"
program="$HOME/.local/bin/floppydisklinux"
unit="floppygamelauncher.service"
unit_path="$config/systemd/user/$unit"
bash_completion="$bash_data/completions/floppydisklinux.bash"
zsh_completion="$data/zsh/site-functions/_floppydisklinux"
approval_dir="$config/floppygamelauncher"
approval_list="$approval_dir/allowed-targets.txt"

# Configuration is user-owned and independent of the installed program.
# Publish a private empty file without replacing an existing entry.
ensure_approval_list() {
    local temporary mode
    if [[ ! -e "$approval_list" && ! -L "$approval_list" ]]; then
        if ! mkdir -p -m 700 -- "$approval_dir" ||
           [[ ! -d "$approval_dir" || ! -O "$approval_dir" || -L "$approval_dir" ]]; then
            printf 'Warning: cannot create approval list directory: %s\n' "$approval_dir" >&2
            return 1
        fi
        temporary="$(mktemp "$approval_dir/.allowed-targets.XXXXXX")" || return 1
        # ln -T creates the destination atomically and never follows a directory symlink.
        if ! ln -T -- "$temporary" "$approval_list"; then
            rm -f -- "$temporary"
            # Another writer may have created the list; preserve that entry.
            [[ -e "$approval_list" || -L "$approval_list" ]] || return 1
        else
            rm -f -- "$temporary"
        fi
    fi
    if [[ ! -f "$approval_list" || ! -O "$approval_list" || ! -r "$approval_list" ]]; then
        printf 'Warning: approval list must be a readable regular file owned by you: %s\n' "$approval_list" >&2
        return 1
    fi
    if ! mode="$(stat -Lc '%a' -- "$approval_list")" ||
       [[ ! "$mode" =~ ^[0-7]{3,4}$ ]]; then
        printf 'Warning: cannot verify approval list permissions: %s\n' "$approval_list" >&2
        return 1
    fi
    if (( (8#$mode & 0022) != 0 )); then
        printf 'Warning: approval list is writable by group or others; local targets will be rejected: %s\n' "$approval_list" >&2
        return 1
    fi
    return 0
}

# Install completion definitions. Enable startup hooks only after a successful service installation.
sources=("$source_dir/floppydisklinux" "$source_dir/$unit" "$source_dir/floppydisklinux.bash" "$source_dir/_floppydisklinux")
destinations=("$program" "$unit_path" "$bash_completion" "$zsh_completion")
modes=(755 644 644 644)
for file in "${sources[@]}"; do
    [[ -f "$file" && -r "$file" ]] || die "Missing installation file: $file"
done
bash -n "$source_dir/floppydisklinux" || die "Invalid launcher script."
bash -n "$source_dir/floppydisklinux.bash" || die "Invalid Bash completion."
for file in "${destinations[@]}"; do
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
    local rc=$? failed=0 i
    trap - EXIT INT TERM
    if (( rc != 0 && changed )); then
        printf 'Installation failed; restoring previous files and service state.\n' >&2
        systemctl --user stop "$unit" >/dev/null 2>&1 || true
        if [[ "$old_enabled" != enabled && -f "$unit_path" ]]; then
            systemctl --user disable "$unit" >/dev/null 2>&1 || failed=1
        fi
        for i in "${!destinations[@]}"; do
            if [[ -f "$backup/$i" ]]; then
                cp -p -- "$backup/$i" "${destinations[i]}" || failed=1
            else
                rm -f -- "${destinations[i]}" || failed=1
            fi
        done
        systemctl --user daemon-reload || failed=1
        if [[ "$old_enabled" == enabled ]]; then
            systemctl --user enable "$unit" || failed=1
        fi
        if (( old_active )); then systemctl --user start "$unit" || failed=1; fi
    fi
    if (( failed )); then
        printf 'Rollback incomplete. Backup retained at %s\n' "$backup" >&2
    else
        for i in "${!destinations[@]}"; do
            rm -f -- "$backup/$i"
        done
        rmdir -- "$backup"
    fi
    exit "$rc"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
for i in "${!destinations[@]}"; do
    [[ ! -f "${destinations[i]}" ]] || cp -p -- "${destinations[i]}" "$backup/$i"
done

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

for i in "${!destinations[@]}"; do
    install -D -m "${modes[i]}" -- "${sources[i]}" "${destinations[i]}"
done
systemctl --user daemon-reload
systemctl --user enable --now "$unit"
systemctl --user is-active --quiet "$unit" || die "The service did not start."

printf '\nInstalled: '
"$program" --version
printf 'User service enabled and started. Existing configuration preserved.\n'
# A missing or unsuitable approval list must not disable URI launches.
# Do not change permissions or contents of an existing configuration.
if ensure_approval_list; then
    printf 'Approval list: %s\n' "$approval_list"
else
    printf 'Warning: approval list needs attention; existing configuration was not overwritten.\n' >&2
fi
printf 'Launcher: %s\nView logs: %s --log\n' "$program" "$program"

printf 'Bash completion: %s\nZsh completion: %s\n' "$bash_completion" "$zsh_completion"
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    printf 'Add ~/.local/bin to your shell PATH to use floppydisklinux by name.\n'
fi
# Completion setup is best-effort; do not undo a working service for a shell configuration issue.
changed=0
if (( completion_setup )); then
    setup_shell_completion add
    printf 'Open a new terminal to load completion. See README.md for manual setup if needed.\n'
else
    printf 'Shell startup files left untouched. See README.md for manual setup.\n'
fi
#!/usr/bin/env bash
# Install or update FloppyGameLauncher for the current desktop user.
set -euo pipefail

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

if [[ ${1:-} == --help && $# == 1 ]]; then
    printf 'Usage: bash ./install.sh [--no-completion-setup]\nInstalls or updates the launcher and enables its user service.\nEnables shell completion by default; skip startup-file changes with --no-completion-setup.\nExisting configuration and approved targets are preserved. No sudo.\n'
    exit 0
fi
completion_setup=1
if [[ ${1:-} == --no-completion-setup && $# == 1 ]]; then
    completion_setup=0
else
    (( $# == 0 )) || die "Use --help for usage."
fi
(( EUID != 0 )) || die "Run as your desktop user, not root."

# Check dependencies before changing anything.
for cmd in bash cat lsblk findmnt udevadm udisksctl xdg-open realpath head timeout flock stdbuf systemctl systemd-run journalctl install dirname mktemp cp rm rmdir mv mkdir ln stat; do
    command -v "$cmd" >/dev/null 2>&1 || die "Missing dependency: $cmd"
done
[[ ${HOME:-} == /* && -d "$HOME" ]] || die "Invalid HOME."
config="${XDG_CONFIG_HOME:-$HOME/.config}"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
bash_data="${BASH_COMPLETION_USER_DIR:-$data/bash-completion}"
runtime="${XDG_RUNTIME_DIR:-}"
[[ "$config" == /* ]] || die "XDG_CONFIG_HOME must be absolute."
[[ "$data" == /* && "$bash_data" == /* ]] || die "Completion directories must be absolute."
[[ "$runtime" == /* && -d "$runtime" && -O "$runtime" ]] || die "No valid XDG_RUNTIME_DIR."

# The launcher uses systemd-run --expand-environment=no (systemd 254+).
systemd_version="$(systemd-run --version)"
read -r _ major _ <<< "$systemd_version"
[[ "$major" =~ ^[0-9]+$ ]] && (( major >= 254 )) || die "systemd 254 or later is required."
systemctl --user show-environment >/dev/null || die "User systemd manager is unavailable."
systemctl --user is-active --quiet graphical-session.target || die "Run from an active graphical user session."

source_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
[[ -f "$source_dir/shell-completion-setup.sh" && -r "$source_dir/shell-completion-setup.sh" ]] || die "Missing shell-completion-setup.sh."
bash -n "$source_dir/shell-completion-setup.sh" || die "Invalid shell completion helper."
source "$source_dir/shell-completion-setup.sh"
program="$HOME/.local/bin/floppydisklinux"
unit="floppygamelauncher.service"
unit_path="$config/systemd/user/$unit"
bash_completion="$bash_data/completions/floppydisklinux.bash"
zsh_completion="$data/zsh/site-functions/_floppydisklinux"
approval_dir="$config/floppygamelauncher"
approval_list="$approval_dir/allowed-targets.txt"

# Configuration is user-owned and independent of the installed program.
# Publish a private empty file without replacing an existing entry.
ensure_approval_list() {
    local temporary mode
    if [[ ! -e "$approval_list" && ! -L "$approval_list" ]]; then
        if ! mkdir -p -m 700 -- "$approval_dir" ||
           [[ ! -d "$approval_dir" || ! -O "$approval_dir" || -L "$approval_dir" ]]; then
            printf 'Warning: cannot create approval list directory: %s\n' "$approval_dir" >&2
            return 1
        fi
        temporary="$(mktemp "$approval_dir/.allowed-targets.XXXXXX")" || return 1
        # ln -T creates the destination atomically and never follows a directory symlink.
        if ! ln -T -- "$temporary" "$approval_list"; then
            rm -f -- "$temporary"
            # Another writer may have created the list; preserve that entry.
            [[ -e "$approval_list" || -L "$approval_list" ]] || return 1
        else
            rm -f -- "$temporary"
        fi
    fi
    if [[ ! -f "$approval_list" || ! -O "$approval_list" || ! -r "$approval_list" ]]; then
        printf 'Warning: approval list must be a readable regular file owned by you: %s\n' "$approval_list" >&2
        return 1
    fi
    if ! mode="$(stat -Lc '%a' -- "$approval_list")" ||
       [[ ! "$mode" =~ ^[0-7]{3,4}$ ]]; then
        printf 'Warning: cannot verify approval list permissions: %s\n' "$approval_list" >&2
        return 1
    fi
    if (( (8#$mode & 0022) != 0 )); then
        printf 'Warning: approval list is writable by group or others; local targets will be rejected: %s\n' "$approval_list" >&2
        return 1
    fi
    return 0
}

# Install completion definitions. Enable startup hooks only after a successful service installation.
sources=("$source_dir/floppydisklinux" "$source_dir/$unit" "$source_dir/floppydisklinux.bash" "$source_dir/_floppydisklinux")
destinations=("$program" "$unit_path" "$bash_completion" "$zsh_completion")
modes=(755 644 644 644)
for file in "${sources[@]}"; do
    [[ -f "$file" && -r "$file" ]] || die "Missing installation file: $file"
done
bash -n "$source_dir/floppydisklinux" || die "Invalid launcher script."
bash -n "$source_dir/floppydisklinux.bash" || die "Invalid Bash completion."
for file in "${destinations[@]}"; do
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
    local rc=$? failed=0 i
    trap - EXIT INT TERM
    if (( rc != 0 && changed )); then
        printf 'Installation failed; restoring previous files and service state.\n' >&2
        systemctl --user stop "$unit" >/dev/null 2>&1 || true
        if [[ "$old_enabled" != enabled && -f "$unit_path" ]]; then
            systemctl --user disable "$unit" >/dev/null 2>&1 || failed=1
        fi
        for i in "${!destinations[@]}"; do
            if [[ -f "$backup/$i" ]]; then
                cp -p -- "$backup/$i" "${destinations[i]}" || failed=1
            else
                rm -f -- "${destinations[i]}" || failed=1
            fi
        done
        systemctl --user daemon-reload || failed=1
        if [[ "$old_enabled" == enabled ]]; then
            systemctl --user enable "$unit" || failed=1
        fi
        if (( old_active )); then systemctl --user start "$unit" || failed=1; fi
    fi
    if (( failed )); then
        printf 'Rollback incomplete. Backup retained at %s\n' "$backup" >&2
    else
        for i in "${!destinations[@]}"; do
            rm -f -- "$backup/$i"
        done
        rmdir -- "$backup"
    fi
    exit "$rc"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
for i in "${!destinations[@]}"; do
    [[ ! -f "${destinations[i]}" ]] || cp -p -- "${destinations[i]}" "$backup/$i"
done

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

for i in "${!destinations[@]}"; do
    install -D -m "${modes[i]}" -- "${sources[i]}" "${destinations[i]}"
done
systemctl --user daemon-reload
systemctl --user enable --now "$unit"
systemctl --user is-active --quiet "$unit" || die "The service did not start."

printf '\nInstalled: '
"$program" --version
printf 'User service enabled and started. Existing configuration preserved.\n'
# A missing or unsuitable approval list must not disable URI launches.
# Do not change permissions or contents of an existing configuration.
if ensure_approval_list; then
    printf 'Approval list: %s\n' "$approval_list"
else
    printf 'Warning: approval list needs attention; existing configuration was not overwritten.\n' >&2
fi
printf 'Launcher: %s\nView logs: %s --log\n' "$program" "$program"

printf 'Bash completion: %s\nZsh completion: %s\n' "$bash_completion" "$zsh_completion"
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    printf 'Add ~/.local/bin to your shell PATH to use floppydisklinux by name.\n'
fi
# Completion setup is best-effort; do not undo a working service for a shell configuration issue.
changed=0
if (( completion_setup )); then
    setup_shell_completion add
    printf 'Open a new terminal to load completion. See LINUX.md for manual setup if needed.\n'
else
    printf 'Shell startup files left untouched. See LINUX.md for manual setup.\n'
fi
