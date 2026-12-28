#!/bin/zsh

# set -e : エラーが発生したらスクリプトを終了
# set -u : 未定義の変数を使ったらエラー
set -eu

# 現在のスクリプトのディレクトリを取得
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

echo "🔧 Installing dotfiles from: $DOTFILES_DIR"

# 対象となる dotfile の一覧
DOTFILES=(
  "gitconfig"
  "gitconfig-main"
  "gitignore"
  "inputrc"
  "lv"
  "screenrc"
  "sqliterc"
  "zshenv"
  "zshrc"
)

# リンク先 → リンク元
typeset -A LINKS
for file in $DOTFILES; do
  LINKS[$HOME/.$file]="$DOTFILES_DIR/dot.$file"
done
LINKS[$HOME/.claude/CLAUDE.md]="$DOTFILES_DIR/claude/CLAUDE.md"
# 他のスキルに触らないよう、スキルのフォルダ単位でリンクする
for skill in "$DOTFILES_DIR"/claude/skills/*(N/); do
  LINKS[$HOME/.claude/skills/${skill:t}]="$skill"
done

confirm_replacement() {
  local dest reply=""
  local -a existing

  for dest in ${(ok)LINKS}; do
    if [[ -e "$dest" && ! -L "$dest" && ! "$dest" -ef "${LINKS[$dest]}" ]]; then
      existing+=("$dest")
    fi
  done
  if (( ${#existing} == 0 )); then
    return
  fi

  echo "⚠️  次のファイルやフォルダは、リンクに置き換わります。"
  printf '   %s\n' "${existing[@]}"
  echo "   元の内容は $BACKUP_DIR に退避され、書かれている固有設定は効かなくなります。"
  echo "   必要な固有設定は、先に README の「端末固有の設定」に示す場所へ移してください。"

  if [[ ! -t 0 ]]; then
    echo "❌ 対話できないため、中止しました。既存の設定は変更していません。" >&2
    exit 1
  fi
  printf '続けますか？ [y/N] '
  read -r reply || true
  if [[ "$reply" != [yY] && "$reply" != [yY][eE][sS] ]]; then
    echo "中止しました。既存の設定は変更していません。"
    exit 1
  fi
}

link() {
  local src="$1" dest="$2"

  if [[ "$dest" -ef "$src" ]]; then
    return
  fi

  if [[ -L "$dest" || -e "$dest" ]]; then
    echo "⚠️  $dest が既に存在します。$BACKUP_DIR にバックアップします。"
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
  fi

  echo "➡️  $src → $dest"
  ln -s "$src" "$dest"
}

confirm_replacement

"$DOTFILES_DIR/install_packages.sh"

mkdir -p "$HOME/.claude/skills"
for dest in ${(ok)LINKS}; do
  link "${LINKS[$dest]}" "$dest"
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
