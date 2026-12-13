# zoxide: `z foo` jumps to the most-used directory matching foo, `zi` picks with fzf
if status is-interactive; and type -q zoxide
    zoxide init fish | source
end
