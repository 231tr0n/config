function kview --description 'View images, videos, and audio in kitty'
    if test (count $argv) -eq 0
        echo 'usage: kview FILE...' >&2
        return 2
    end

    set -l status_code 0
    for file in $argv
        if not test -f "$file"
            echo "kview: not a file: $file" >&2
            set status_code 1
            continue
        end

        set -l mime (file --brief --mime-type -- "$file")
        switch "$mime"
            case 'image/*'
                if not type -q kitten
                    echo 'kview: kitten not found' >&2
                    return 1
                end
                if contains -- "$mime" image/gif image/webp image/apng
                    # Keep animations intact instead of converting only the first frame.
                    command kitten icat --fit both --align center --passthrough=detect -- "$file"
                else
                    set -l shown 0
                    if type -q ffmpeg
                        set -l tmp (mktemp --suffix=.png)
                        if command ffmpeg -hide_banner -loglevel error -y -i "$file" -frames:v 1 "$tmp"
                            and command kitten icat --fit both --align center --passthrough=detect -- "$tmp"
                            set shown 1
                        end
                        rm -f -- "$tmp"
                    end
                    if test $shown -eq 0
                        # Fallback for formats ffmpeg cannot decode.
                        command kitten icat --fit both --align center --passthrough=detect -- "$file"
                    end
                end
            case 'video/*'
                if not type -q mpv
                    echo 'kview: mpv not found (install with: sudo dnf install mpv)' >&2
                    return 1
                end
                # Highest-quality scaling/dithering; no sw-fast, which downgrades to bilinear.
                set -l mpv_opts --vo=kitty --vo-kitty-use-shm=yes --really-quiet
                set -a mpv_opts --sws-scaler=lanczos --zimg-scaler=lanczos --zimg-dither=error-diffusion
                set -a mpv_opts --sws-fast=no --zimg-fast=no --correct-downscaling=yes --linear-downscaling=yes
                set -a mpv_opts --audio-resample-filter-size=32
                if set -q TMUX
                    set -a mpv_opts --vo-kitty-auto-multiplexer-passthrough=yes
                end
                command mpv $mpv_opts -- "$file"
                # Work around mpv 0.41's vo=kitty sending an unterminated
                # delete-all sequence on exit, which swallows the shell prompt.
                if set -q TMUX
                    printf "\033Ptmux;\033\033\\\\\033\\\\"
                else
                    printf "\033\\\\"
                end
                printf '\033[?25h\033[?1000l\033[?1002l\033[?1003l\033[?1006l\033[?1049l'
                if set -q TMUX
                    command sleep 0.05
                    set -l client
                    if set -q TMUX_PANE
                        set client (command tmux display-message -p -t "$TMUX_PANE" '#{client_name}' 2>/dev/null)
                    end
                    if test -n "$client"
                        command tmux refresh-client -t "$client" 2>/dev/null
                    else
                        command tmux refresh-client 2>/dev/null
                    end
                end
            case 'audio/*'
                if not type -q mpv
                    echo 'kview: mpv not found (install with: sudo dnf install mpv)' >&2
                    return 1
                end
                # Pass audio straight through; use mpv's best resampling filter if conversion is needed.
                command mpv --no-video --audio-resample-filter-size=32 -- "$file"
            case '*'
                echo "kview: unsupported file type ($mime): $file" >&2
                set status_code 1
        end
    end
    return $status_code
end
