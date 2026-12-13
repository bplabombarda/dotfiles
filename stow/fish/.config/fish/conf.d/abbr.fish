# Git abbreviations: they expand as you type, so history shows the full command
if status is-interactive
    abbr -a g    git
    abbr -a gs   git status
    abbr -a ga   git add
    abbr -a gaa  git add --all
    abbr -a gc   git commit
    abbr -a gcm  git commit -m
    abbr -a gca  git commit --amend
    abbr -a gd   git diff
    abbr -a gds  git diff --staged
    abbr -a gl   git log --oneline --graph --decorate
    abbr -a gb   git branch
    abbr -a gsw  git switch
    abbr -a gswc git switch -c
    abbr -a gp   git push
    abbr -a gpl  git pull
    abbr -a gf   git fetch
    abbr -a gst  git stash
    abbr -a gstp git stash pop
end
