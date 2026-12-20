# localization: skip(private)
function __fish_print_mounted --description 'Print mounted devices'
    set -l mounted
    if test -r /etc/mtab
        set mounted (string replace -r '\S+ (\S+) .*' '$1' </etc/mtab | string replace -a "\040" " " | string replace -a "\011" \t | string replace -a "\012" \n | string replace -a "\\\\" "\\")
    else
        set mounted (mount | string replace -r '^(\S+) \S+ (\S+) .*' '$1\n$2' | string replace -r '[\d.]*:/' / | string match '/*')
    end
    set -l token (commandline -ct 2>/dev/null)
    __fish_print_mounted_for_token "$token" $mounted
end
function __fish_print_mounted_for_token --argument-names token
    set -e argv[1]
    if string match -qr -- '^-.*=' $token
        set token (string replace -r -- '^-.*?=' '' $token)
    end
    set -l base
    set -l prefix
    if test "$token" = '~'; or string match -q -- '~/*' $token
        set base $HOME
        set prefix '~'
    else if string match -qr -- '^(\.\./)+' $token; or test "$token" = '..'
        set -l leading (string match -r -- '^(\.\./)+' $token)
        set -l ups 1
        if set -q leading[1]
            set ups (math (string length -- $leading[1]) / 3)
        end
        set base $PWD
        set prefix '..'
        while test $ups -gt 1
            set base (path dirname -- $base)
            set prefix $prefix/..
            set ups (math $ups - 1)
        end
        set base (path dirname -- $base)
    else if test "$token" = '.'; or string match -q -- './*' $token
        set base $PWD
        set prefix '.'
    else if test -z "$token"; or string match -q -- '/*' $token; or string match -q -- '~*' $token
        if set -q argv[1]
            printf '%s\n' $argv
        end
        return
    else
        set base $PWD
        set prefix ''
    end
    for mount in $argv
        set -l rel
        if test "$mount" = "$base"
            set rel ''
        else if test "$base" = /
            if string match -q -- '/*' $mount
                set rel (string sub -s 2 -- $mount)
            end
        else if test (string sub -l (math (string length -- $base) + 1) -- $mount) = "$base/"
            set rel (string sub -s (math (string length -- $base) + 2) -- $mount)
        end
        if not set -q rel[1]
            echo $mount
        else if test -z "$rel"
            if test -n "$prefix"
                echo $prefix
            else
                echo .
            end
        else if test -n "$prefix"
            echo $prefix/$rel
        else
            echo $rel
        end
    end
end
