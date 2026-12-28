# for Charset
export LANG=ja_JP.UTF-8

# ANSI Color
export LSCOLORS=gxfxcxdxbxegedabagacad

export BLOCKSIZE=k

# PATH
######################################
# homebrew
######################################
# for Apple silicon
export PATH="/opt/homebrew/bin:$PATH"
# for Intel
#export PATH=/usr/local/bin:$PATH

# LV
export PAGER=lv
export LESSCHARSET=utf-8

[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
