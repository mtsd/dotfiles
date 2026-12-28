#!/bin/zsh

# set -e : エラーが発生したらスクリプトを終了
# set -u : 未定義の変数を使ったらエラー
set -eu

# 現在のスクリプトのディレクトリを取得
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

echo "🔧 Installing dotfiles from: $DOTFILES_DIR"

"$DOTFILES_DIR/install_packages.sh"

# 対象となる dotfile の一覧
DOTFILES=(
  "gitconfig"
  "gitconfig-main"
  "gitignore"
  "inputrc"
  "lvrc"
  "rvmrc"
  "screenrc"
  "sqliterc"
  "zshenv"
  "zshrc"
)

# 各ファイルに対してシンボリックリンクを作成
for file in $DOTFILES; do
  src="$DOTFILES_DIR/dot.$file"
  dest="$HOME/.$file"

  if [[ -L "$dest" && "$dest" -ef "$src" ]]; then
    continue
  fi

  if [[ -L "$dest" || -e "$dest" ]]; then
    echo "⚠️  $dest が既に存在します。$BACKUP_DIR にバックアップします。"
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
  fi

  echo "➡️  $src → $dest"
  ln -s "$src" "$dest"
done

# 端末固有の設定の置き場所。リポジトリには入れない
for dest in "$HOME/.zshenv.local" "$HOME/.gitconfig.local"; do
  if [[ ! -e "$dest" && ! -L "$dest" ]]; then
    echo "🆕 $dest を作成します。"
    (umask 077 && : > "$dest")
  fi
done

if [[ ! -e "$HOME/.zsh" && ! -L "$HOME/.zsh" ]]; then
  echo "🆕 $HOME/.zsh を作成します。"
  (umask 077 && mkdir "$HOME/.zsh")
fi

echo "✅ すべてのシンボリックリンクを作成しました！"
