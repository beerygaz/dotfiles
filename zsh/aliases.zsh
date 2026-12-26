## Colorize the ls output ##
if [[ "$OSTYPE" == darwin* ]]; then
    alias ls='ls -FHG'
else
    alias ls='ls -FH --color=auto'
fi
alias vimalias='vim ~/.dotfiles/zsh/aliases.zsh;source ~/.dotfiles/zsh/aliases.zsh'
alias logsys='multitail /var/log/syslog'
alias 'az al'='az account list -o table'
# macOS aliasses
if [[ $OSTYPE == darwin* ]]; then
    alias flush='dscacheutil -flushcache'
fi

if (( $+commands[bat] )); then
    alias cat='bat'
elif (( $+commands[batcat] )); then
    alias cat='batcat'
fi
alias dps='docker ps --format "table {{.Image}}\t{{.Ports}}\t{{.Names}}"'

tmux() {
    if (( $# )); then
        command tmux "$@"
    elif command tmux has-session 2>/dev/null; then
        command tmux attach-session
    else
        command tmux new-session
    fi
}

# Dotfiles management helpers
dotstatus() {
    local repo="${DOTFILES_DIR:-$HOME/.dotfiles}"
    if (( ! $+commands[git] )); then
        print -u2 -- "dotstatus: git is not installed or not in PATH"
        return 1
    fi
    if [[ "$(git -C "$repo" rev-parse --is-inside-work-tree 2>/dev/null)" != "true" ]]; then
        print -u2 -- "dotstatus: not a git repository: $repo"
        return 1
    fi
    git -C "$repo" status --short --branch --ignore-submodules=untracked
}

dotsync() {
    local repo="${DOTFILES_DIR:-$HOME/.dotfiles}"
    local no_reload=0
    local arg
    for arg in "$@"; do
        case "$arg" in
            --no-reload)
                no_reload=1
                ;;
            *)
                print -u2 -- "dotsync: unknown option: $arg"
                print -u2 -- "usage: dotsync [--no-reload]"
                return 1
                ;;
        esac
    done

    if (( ! $+commands[git] )); then
        print -u2 -- "dotsync: git is not installed or not in PATH"
        return 1
    fi
    if [[ "$(git -C "$repo" rev-parse --is-inside-work-tree 2>/dev/null)" != "true" ]]; then
        print -u2 -- "dotsync: not a git repository: $repo"
        return 1
    fi

    local dirty
    dirty="$(git -C "$repo" status --porcelain --ignore-submodules=untracked)" || {
        print -u2 -- "dotsync: failed to check working tree status in $repo"
        return 1
    }
    if [[ -n "$dirty" ]]; then
        print -u2 -- "dotsync: working tree is not clean in $repo; commit or stash changes before syncing."
        print -u2 -- "$dirty"
        return 1
    fi

    if ! git -C "$repo" pull --ff-only; then
        print -u2 -- "dotsync: fast-forward pull failed in $repo"
        return 1
    fi

    if (( no_reload )); then
        return 0
    fi

    if [[ -o interactive ]]; then
        if [[ -o login ]]; then
            exec zsh -l
        else
            exec zsh
        fi
    else
        print -- "dotsync: sync succeeded (non-interactive shell; skipping reload)"
    fi
}
