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

installed() {
  brew list "$1" --versions "$2" > /dev/null 2>&1
}

install() {
  echo "🍺 ${2:t} をインストールします。"
  brew install "$1" "$2" && return
  warn "${2:t} をインストールできませんでした。原因を解消してから、$SCRIPT を再実行してください。"
  return 1
}

installed --cask ghostty || install --cask ghostty
installed --formula herdr || install --formula herdr

# 外部の tap は、tap を含む名前で指定すると、この formula だけが信頼される
borders=felixkratz/formulae/borders
if ! installed --formula borders && install --formula "$borders"; then
  brew services start "$borders" ||
    warn "borders の自動起動を登録できませんでした。後で次のコマンドを実行してください: brew services start $borders"
fi

exit 0
