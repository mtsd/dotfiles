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

# 端末固有の設定。リポジトリには入れない
if [ -f "$HOME/.zshenv.local" ]; then
  source "$HOME/.zshenv.local"
fi
