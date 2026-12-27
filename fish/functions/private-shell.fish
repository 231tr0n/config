function private-shell --description 'Open a shell with no fish, zoxide or tmux history'
    if set -q TMUX
        if type -q kitty
            # Open a fresh terminal outside tmux; strip TMUX so it is not nested.
            env -u TMUX -u TMUX_PANE kitty --detach --class private-shell --title 'private shell' fish --private
            return
        end
        echo 'private-shell: you are inside tmux; run `fish --private` from a terminal outside tmux.' >&2
        return 1
    end
    exec fish --private
end
