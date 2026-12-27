if status is-interactive
    set fish_greeting
    set fish_prompt_pwd_dir_length 0
    set fish_cursor_default block
    set fish_cursor_insert line
    set fish_cursor_replace_one block
    set fish_cursor_replace line
    set fish_cursor_visual block
    function vman
        man $argv | vim -RM -c ':set syntax=man' -
    end
    function rr
        rm -r $argv
    end
    function rf
        rm -rf $argv
    end
    function mkdirp
        mkdir -p $argv
    end
    function rmdirp
        rmdir -p $argv
    end
    function cf
        wl-copy <$argv
    end
    function cr
        cp -r $argv
    end
    function mvno
        mv -n $argv
    end
    function fzfopen
        set -l file (fd --type f --hidden --exclude .git | fzf-tmux -p --reverse)
        and nvim $file
    end
    function gitgraph
        git log --all --graph --decorate --pretty="%C(blue)%h %C(yellow)%ad %C(red)%an%C(green)%d%Creset%n%C(magenta)%s%Creset" --abbrev-commit --date=short
    end
    fish_vi_key_bindings
end

fish_add_path $HOME/go/bin $HOME/.local/bin $HOME/.luarocks/bin

if type -q zoxide
    if set -q fish_private_mode
        # Keep zoxide completely isolated: queries see nothing and writes go to a temp DB.
        set -gx _ZO_DATA_DIR (mktemp -d)
        function __zoxide_private_cleanup --on-event fish_exit
            test -n "$_ZO_DATA_DIR"; and rm -rf -- "$_ZO_DATA_DIR"
        end
    end
    zoxide init --cmd cd fish | source
end
if type -q fzf
    fzf --fish | source
end
if type -q bat
    bat --completion fish | source
end

set -gx FZF_DEFAULT_OPTS "--style full --color 16 --reverse"
set -gx BAT_THEME ansi

if status is-interactive
    and not set -q TMUX
    and not set -q fish_private_mode
    if type -q wslinfo
        tmux -2u new-session -A -s main
    else
        exec tmux -2u new-session -A -s main
    end
end
