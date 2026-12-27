#!/usr/bin/env bash
# Shared installer/uninstaller helpers. Never execute user startup files.
# Manage one guarded line per shell, preserving all other startup-file content.

completion_warning() {
    printf 'Warning: %s. See README.md for manual completion setup.\n' "$*" >&2
}

completion_lines() {
    local bash_file zsh_file
    printf -v bash_file '%q' "$bash_completion"
    printf -v zsh_file '%q' "$zsh_completion"
    BASH_HOOK="if [[ -r $bash_file ]]; then source $bash_file; fi"
    # Zsh supports autoloading a function by absolute path; no fpath edits needed.
    ZSH_HOOK="if [[ -r $zsh_file ]]; then if (( ! \$+functions[compdef] )); then autoload -Uz compinit; compinit -i; fi; if (( \$+functions[compdef] )); then autoload -Uz $zsh_file; compdef _floppydisklinux floppydisklinux; fi; fi"
}

# Read text without losing its final newlines. Refuse binary startup files.
read_startup() {
    STARTUP_CONTENT=""
    local rc
    if IFS= read -r -d '' STARTUP_CONTENT < "$1"; then
        return 1
    else
        rc=$?
        [[ $rc == 1 ]]
    fi
}

update_completion_startup() {
    local action="$1" file="$2" hook="$3" parent
    local tag=' # FloppyGameLauncher managed completion'
    local original="" updated="" padded needle prefix suffix line tmp variant
    local existed=0 matched=0
    parent="${file%/*}"

    if [[ -L "$file" || ( -e "$file" && ( ! -f "$file" || ! -O "$file" || ! -r "$file" || ! -w "$file" ) ) ]]; then
        completion_warning "Not editing unusual or non-writable startup file: $file"
        return 1
    fi
    if [[ -f "$file" ]]; then
        existed=1
        read_startup "$file" || { completion_warning "Not editing non-text startup file: $file"; return 1; }
        original="$STARTUP_CONTENT"
    elif [[ "$action" == remove ]]; then
        return 0
    fi

    # Whole-line match, including files with no final LF.
    padded=$'\n'"$original"$'\n'
    for variant in "" ' (added newline)' ' (created file)'; do
        line="$hook$tag$variant"
        needle=$'\n'"$line"$'\n'
        if [[ "$padded" == *"$needle"* ]]; then
            matched=1
            if [[ "$action" == add ]]; then
                return 0
            fi
            prefix="${padded%%"$needle"*}"
            suffix="${padded#*"$needle"}"
            if [[ "$variant" == ' (created file)' && "$original" == "$line"$'\n' ]]; then
                # A file created solely by the installer can be removed entirely.
                read_startup "$file" && [[ "$STARTUP_CONTENT" == "$original" ]] && [[ ! -L "$file" ]] &&
                    rm -f -- "$file" || { completion_warning "Could not remove startup file: $file"; return 1; }
                printf 'Completion setup removed: %s\n' "$file"
                return 0
            fi
            padded="$prefix"$'\n'"$suffix"
            # Drop the artificial boundary newlines.
            updated="${padded:1:${#padded}-2}"
            if [[ "$variant" == ' (added newline)' && "$suffix" == $'\n' ]]; then
                updated="${updated%$'\n'}"
            fi
            break
        fi
    done

    if [[ "$action" == add ]]; then
        if [[ "$original" == *"$tag"* ]]; then
            completion_warning "An existing or edited managed entry was left untouched: $file"
            return 1
        fi
        variant=""
        updated="$original"
        if (( ! existed )); then
            variant=' (created file)'
        elif [[ -n "$original" && "$original" != *$'\n' ]]; then
            updated+=$'\n'
            variant=' (added newline)'
        fi
        updated+="$hook$tag$variant"$'\n'
    elif (( ! matched )); then
        if [[ "$original" == *"$tag"* ]]; then
            completion_warning "An edited or differently configured managed entry was left untouched: $file"
            return 1
        fi
        return 0
    fi

    [[ -d "$parent" && -w "$parent" ]] ||
        { completion_warning "Startup directory is not writable: $parent"; return 1; }
    tmp="$(mktemp "$parent/.fgl-completion.XXXXXXXX")" ||
        { completion_warning "Could not create temporary file for $file"; return 1; }
    if (( existed )); then
        if ! cp -p -- "$file" "$tmp"; then
            rm -f -- "$tmp"
            completion_warning "Could not preserve startup file permissions: $file"
            return 1
        fi
    fi
    if ! printf '%s' "$updated" > "$tmp"; then
        rm -f -- "$tmp"
        completion_warning "Could not write startup file: $file"
        return 1
    fi
    # Avoid replacing a file changed while the new content was prepared.
    if [[ -L "$file" ]] ||
       { (( existed )) && { ! [[ -f "$file" && -O "$file" ]] || ! read_startup "$file" || [[ "$STARTUP_CONTENT" != "$original" ]]; }; } ||
       { (( ! existed )) && [[ -e "$file" ]]; }; then
        rm -f -- "$tmp"
        completion_warning "Startup file changed during setup: $file"
        return 1
    fi
    if ! mv -fT -- "$tmp" "$file"; then
        rm -f -- "$tmp"
        completion_warning "Could not update startup file: $file"
        return 1
    fi
    printf 'Completion setup %s: %s\n' "$([[ "$action" == add ]] && printf enabled || printf removed)" "$file"
}

setup_shell_completion() {
    local action="$1" zdir="${ZDOTDIR:-$HOME}"
    completion_lines
    # Bash is required by the launcher; configure its interactive startup file.
    update_completion_startup "$action" "$HOME/.bashrc" "$BASH_HOOK" || true
    if [[ "$zdir" != /* ]]; then
        completion_warning "ZDOTDIR is not an absolute path"
    elif [[ "$action" == remove ]] || command -v zsh >/dev/null 2>&1; then
        update_completion_startup "$action" "$zdir/.zshrc" "$ZSH_HOOK" || true
    fi
}
