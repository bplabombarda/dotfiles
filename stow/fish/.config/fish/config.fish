source /usr/share/cachyos-fish-config/cachyos-config.fish

# Aliases
alias c 'clear'
alias cp 'cp -iv'
alias mv 'mv -iv'
alias mkdir 'mkdir -pv'

alias fly 'flyctl'
alias edit 'zeditor'

# No greeting (CachyOS runs fastfetch here by default)
function fish_greeting
end


# Added by Antigravity CLI installer
set -gx PATH "/home/brett/.local/bin" $PATH
