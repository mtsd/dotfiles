#!/bin/zsh
set -eu

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "⏭️  macOS ではないため、パッケージの導入を飛ばします。"
  exit 0
fi

if ! command -v brew > /dev/null; then
  echo "❌ Homebrew が見つかりません。https://brew.sh の手順で入れ、PATH を通してから再実行してください。" >&2
  exit 1
fi

for formula in git lv curl; do
  if ! brew list --formula --versions "$formula" > /dev/null 2>&1; then
    echo "🍺 $formula をインストールします。"
    brew install --formula "$formula"
  fi
done
