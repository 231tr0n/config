#!/usr/bin/env bash
# Attach to the persistent OpenCode TUI session inside a tmux popup.
# The session is recreated when its pane died (remain-on-exit) or when it was
# started in a different project directory than the popup is opened from.

sock="${TMUX%%,*}"
sess="opencode-popup"
cwd="$PWD"

if tmux -S "$sock" has-session -t "=$sess" 2>/dev/null; then
    dir="$(tmux -S "$sock" display-message -p -t "=$sess:" '#{pane_current_path}' 2>/dev/null)"
    dead="$(tmux -S "$sock" display-message -p -t "=$sess:" '#{pane_dead}' 2>/dev/null)"
    if [ "$dead" = 1 ] || [ "$dir" != "$cwd" ]; then
        tmux -S "$sock" kill-session -t "=$sess"
    fi
fi

if ! tmux -S "$sock" has-session -t "=$sess" 2>/dev/null; then
    tmux -S "$sock" new-session -d -s "$sess" -c "$cwd" -n opencode opencode
    tmux -S "$sock" set-option -t "=$sess" status off
fi

env -u TMUX exec tmux -S "$sock" attach-session -t "=$sess"
