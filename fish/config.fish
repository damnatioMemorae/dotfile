set -gx EDITOR nvim
set fish_transient_prompt
set -gx PATH \
    $PATH \
    "$HOME/.cargo/bin" \
    "$HOME/go/bin" \
    "$HOME/.local/share/bin/lua" \
    "$HOME/.local/share/bin" \
    "$HOME/.local/bin" \
    "$HOME/.ghcup/bin"

set -gx FZF_DEFAULT_OPTS '
        --color=fg:#6c7086,fg+:,bg:,bg+:#0e0e16
        --color=hl:#cdd6f4,hl+:#F38BA8,info:#f9e2af,marker:#F38BA8
        --color=prompt:#f9e2af,spinner:#f9e2af,pointer:#af5fff,header:#ababab
        --color=gutter:#0e0e16,border:#0e0e16,label:#cdd6f4,query:#cdd6f4
        --border="none" --border-label-pos="0" --preview-window="border-bold"
        --padding="1" --margin="0" --prompt="> " --marker="󰨓 "
        --pointer="" --separator="" --scrollbar="" --layout="reverse" --preview-window=right,60%
        '

function fish_greeting
end
function fish_prompt
    set -g __fish_git_prompt_showupstream auto
    echo -n (set_color red)(prompt_pwd)(set_color normal)' '
    # printf '%s %s$' $PWD (fish_git_prompt)
end

function commandNotFoundHandler
    set -l purple (set_color --bold magenta)
    set -l bright (set_color --bold)
    set -l green (set_color --bold green)
    set -l reset (set_color normal)
    printf '%sfish: command not found: %s%s\n' $purple $argv[1] $reset
    set -l command $argv[1]
    set -l entries (pacman -F --machinereadable -- "/usr/bin/$command" 2>/dev/null)
    if test (count $entries) -gt 0
        printf '%s%s%s may be found in the following packages:\n' \
            $bright $command $reset
        set -l pkg ''
        for entry in $entries
            set -l fields (string split0 -- $entry)
            if test (count $fields) -ge 4
                if test "$pkg" != "$fields[2]"
                    printf '%s%s/%s %s%s%s\n' \
                        $purple $fields[1] $bright $fields[2] $green $fields[3]
                end
                printf '    /%s\n' $fields[4]
                set pkg $fields[2]
            end
        end
    end
    return 127
end

set -gx aurhelper
if pacman -Qi yay &>/dev/null
    set -gx aurhelper yay
else if pacman -Qi paru &>/dev/null
    set -gx aurhelper paru
end

alias l='ls --format=single-column'
alias ls='ls -lhc --color'

function un
    $aurhelper -Rns $argv
end
function up
    $aurhelper -Syu --sudoloop $argv
end
function pl
    $aurhelper -Qs $argv
end
function pa
    $aurhelper -Ss $argv
end
function pc
    $aurhelper -Sc $argv
end
function po
    $aurhelper -Qtdq | $aurhelper -Rns -
end

alias S='sudo pacman -S'
alias task='go-task'
alias hx='helix'
alias tarx='tar xzvf'

function tarc
    tar czvf (date '+%y-%m-%d_%H-%M-%S').tar.gz $argv
end

alias sz='clear; source ~/.config/fish/config.fish; clear'
alias t='tmux'

function fzf
    command fzf -m --preview='bat --color=always {}' $argv
end
function yayfind
    set packages (
        $aurhelper -Slq \
        | fzf --border-label="$aurhelper" --multi \
            --preview="$aurhelper -Si {1}"
    )
    if test (count $packages) -gt 0
        $aurhelper -S $packages
    end
end
function pacfind
    set packages (
        pacman -Slq |
        fzf --border-label='pacman' --multi \
            --preview='pacman -Si {1}'
    )
    if test (count $packages) -gt 0
        sudo pacman -S $packages
    end
end
function rmfind
    set packages (
        pacman -Qq |
        fzf --border-label='remove' --multi \
            --preview='pacman -Qi {1}'
    )
    if test (count $packages) -gt 0
        sudo pacman -Rns $packages
    end
end

alias gpg-encrypt='gpg --symmetric --cipher-algo AES256 --s2k-mode 3 --s2k-digest-algo SHA512 --s2k-count 65011712'
alias nvf='nvim ~/.config/fish/config.fish'

alias 2='hyprctl dispatch exit'
alias 1='reboot'
alias 0='shutdown now'
alias .='start-hyprland'

alias ..='cd ..'
alias ...='cd ../..'
alias .3='cd ../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'

alias dots='git add --all; git commit --allow-empty-message -m ""; git push'
alias ga='git add --all'
alias gc='git commit -m 1'
alias gp='git push'
alias lg='lazygit'

alias quit-programming='sudo rm -rf /*'
alias btkb='systemctl --user restart kanata.service'
alias mkdir='mkdir -p'

function yt
    yt-dlp --cookies-from-browser $argv[1] -t mp4 $argv[2]
end
function mp3
    ffmpeg -i $argv[1] -q:a 0 -map a "$argv[1].mp3"
end
function repo
    git init
    git add --all
    git commit --allow-empty-message -m ""
    git branch -M main
    git remote add origin $argv[1]
    git push -u origin main
end
function crun
    if test (count $argv) -eq 0
        return 1
    end
    set -l src $argv[1]
    set -l outfile "$src.out"
    if string match -q '*.cpp' -- $src
        clang++ -std=c++23 -O3 \
            -fsanitize=address,undefined,leak \
            $src -o $outfile; and ./$outfile
    else if string match -q '*.c' -- $src
        clang -O3 \
            -fsanitize=address,undefined,leak \
            $src -o $outfile; and ./$outfile
    else
        echo "Unsupported file type: $src"
        return 1
    end
end
function y
    set -l tmp (mktemp -t 'yazi-cwd.XXXXXX')
    set -l cwd
    yazi $argv --cwd-file="$tmp"
    if test -f $tmp
        set cwd (command cat -- $tmp)
        if test -n "$cwd"; and test "$cwd" != "$PWD"
            cd -- "$cwd"
        end
    end
    rm -f -- "$tmp"
end

set -g fish_history main
set -g fish_hisfile "$XDG_DATA_HOME/fish/fish_history"
set -g fish_history main

zoxide init fish | source

zoxide init fish --cmd cd | source

bind ctrl-p 'yayfind; commandline -f repaint'
bind ctrl-z 'zi; commandline -f repaint'
bind ctrl-h 'cd; commandline -f repaint'
bind ctrl-k 'clear; commandline -f repaint'
bind ctrl-l 'l; commandline -f repaint'
bind ctrl-f 'fg; commandline -f repaint'
bind ctrl-space 'fzf; commandline -f repaint'
bind ctrl-n 'nvim; commandline -f repaint'
bind ctrl-y 'y; commandline -f repaint'
bind alt-g 'dots; commandline -f repaint'
bind alt-b 'btm; commandline -f repaint'
bind alt-z 'sz; commandline -f repaint'
bind alt-t 'tmux attach; commandline -f repaint'
bind alt-u 'up; commandline -f repaint'

if test -z "$DISPLAY"; and test "$XDG_VTNR" = 1
    mkdir -p ~/.cache
    start-hyprland >~/.cache/hyprland.log 2>&1
end
