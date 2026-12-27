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
                set -l mpv_opts --profile=sw-fast --vo=kitty --vo-kitty-use-shm=yes --really-quiet
                if set -q TMUX
                    set -a mpv_opts --vo-kitty-auto-multiplexer-passthrough=yes
                end
                command mpv $mpv_opts -- "$file"
            case 'audio/*'
                if not type -q mpv
                    echo 'kview: mpv not found (install with: sudo dnf install mpv)' >&2
                    return 1
                end
                command mpv --no-video -- "$file"
            case '*'
                echo "kview: unsupported file type ($mime): $file" >&2
                set status_code 1
        end
    end
    return $status_code
end
