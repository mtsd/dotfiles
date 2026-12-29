#!/bin/zsh
# なくても設定に支障がないツールを導入する。失敗しても警告だけを出し、残りを続ける
set -u

SCRIPT="${0:A}"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "⏭️  macOS ではないため、Ghostty、herdr、borders の導入を飛ばします。"
  exit 0
fi

if ! command -v brew > /dev/null; then
  echo "❌ Homebrew が見つかりません。https://brew.sh の手順で入れ、PATH を通してから再実行してください。" >&2
  exit 1
fi

warn() {
  echo "⚠️  $1" >&2
}

install() {
  local name="$1"
  shift
  echo "🍺 $name をインストールします。"
  brew install "$@" && return
  warn "$name をインストールできませんでした。原因を解消してから、$SCRIPT を再実行してください。"
  return 1
}

# Homebrew 以外で入れたものも、導入済みとみなす
if [[ ! -e /Applications/Ghostty.app && ! -e "$HOME/Applications/Ghostty.app" ]] &&
  ! brew list --cask --versions ghostty > /dev/null 2>&1; then
  install Ghostty --cask ghostty
fi

# ~/.local/bin は、PATH にない場合もあるため直接確かめる
if ! command -v herdr > /dev/null && [[ ! -x "$HOME/.local/bin/herdr" ]] &&
  ! brew list --formula --versions herdr > /dev/null 2>&1; then
  install herdr --formula herdr
fi

# 外部の tap は、tap を含む名前で指定すると、この formula だけが信頼される
borders=felixkratz/formulae/borders
if ! command -v borders > /dev/null && ! brew list --formula --versions borders > /dev/null 2>&1; then
  if install borders --formula "$borders"; then
    brew services start "$borders" ||
      warn "borders の自動起動を登録できませんでした。後で次のコマンドを実行してください: brew services start $borders"
  fi
fi

exit 0
