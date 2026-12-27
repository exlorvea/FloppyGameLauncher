# Bash completion for FloppyGameLauncher. 
# This file can be loaded on demand by bash-completion or sourced directly.
_floppydisklinux_complete() {
    local cur="${COMP_WORDS[COMP_CWORD]:-}" options=""
    COMPREPLY=()
    case "$COMP_CWORD" in
        1)
            options="-r --launch -s --status -d --daemon -l --log -lf -v --version -h --help"
            ;;
        2)
            case "${COMP_WORDS[1]:-}" in
                -l|--log) options="-f --follow" ;;
            esac
            ;;
    esac
    if [[ -n "$options" ]]; then
        mapfile -t COMPREPLY < <(compgen -W "$options" -- "$cur")
    fi
    return 0
}

complete -F _floppydisklinux_complete floppydisklinux
