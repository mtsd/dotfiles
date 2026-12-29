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
  "gitconfig-main"
  "gitignore"
  "inputrc"
  "lv"
  "screenrc"
  "sqliterc"
  "tmux.conf"
)

# リンク先 → リンク元
typeset -A LINKS
for file in $DOTFILES; do
  LINKS[$HOME/.$file]="$DOTFILES_DIR/dot.$file"
done
# 他のスキルに触らないよう、スキルのフォルダ単位でリンクする
for skill in "$DOTFILES_DIR"/claude/skills/*(N/); do
  LINKS[$HOME/.claude/skills/${skill:t}]="$skill"
done
for file in "$DOTFILES_DIR"/zsh/functions/*(N.); do
  LINKS[$HOME/.zsh/functions/${file:t}]="$file"
done
# emacs と herdr のフォルダには履歴やログなども保存されるため、ファイル単位でリンクする
LINKS[$HOME/.emacs.d/init.el]="$DOTFILES_DIR/dot.emacs.d/init.el"
LINKS[$HOME/.config/ghostty/config.ghostty]="$DOTFILES_DIR/config.ghostty"
LINKS[$HOME/.config/herdr/config.toml]="$DOTFILES_DIR/herdr/config.toml"
LINKS[$HOME/.config/borders/bordersrc]="$DOTFILES_DIR/borders/bordersrc"

# ツールが書き込むファイルは、リンクせずに共通の設定を読み込む。読み込み元 → 共通の設定
typeset -A INCLUDES=(
  "$HOME/.zshenv" "$DOTFILES_DIR/dot.zshenv"
  "$HOME/.zshrc" "$DOTFILES_DIR/dot.zshrc"
  "$HOME/.gitconfig" "$DOTFILES_DIR/dot.gitconfig"
  "$HOME/.claude/CLAUDE.md" "$DOTFILES_DIR/claude/CLAUDE.md"
)

is_clone_link() {
  local dest="$1" url

  [[ -L "$dest" && -e "$dest" ]] || return 1
  url="$(git -C "${dest:A:h}" config --get remote.origin.url 2> /dev/null)" || return 1
  [[ "${url%.git}" == *github.com[:/]mtsd/dotfiles ]]
}

confirm_replacement() {
  local dest reply=""
  local -a existing

  for dest in ${(ok)LINKS}; do
    if [[ -e "$dest" && ! -L "$dest" && ! "$dest" -ef "${LINKS[$dest]}" ]]; then
      # 内容が同じファイルは、失われる設定がないため確認しない
      [[ -f "$dest" ]] && cmp -s "$dest" "${LINKS[$dest]}" || existing+=("$dest")
    fi
  done
  for dest in ${(ok)INCLUDES}; do
    if [[ -L "$dest" ]]; then
      is_clone_link "$dest" || existing+=("$dest")
    elif [[ -e "$dest" && ! -f "$dest" ]]; then
      existing+=("$dest")
    fi
  done
  if (( ${#existing} == 0 )); then
    return
  fi

  echo "⚠️  次のファイル、フォルダ、リンクは置き換わります。"
  printf '   %s\n' "${existing[@]}"
  echo "   元の内容は $BACKUP_DIR に退避され、そこに書かれている設定は効かなくなります。"
  echo "   必要な設定は、README の「端末固有の設定」に示す場所へ移してください。"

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

move_to_backup() {
  echo "⚠️  $1 が既に存在します。$BACKUP_DIR にバックアップします。"
  mkdir -p "$BACKUP_DIR"
  mv "$1" "$BACKUP_DIR/"
}

link() {
  local src="$1" dest="$2"

  if [[ "$dest" -ef "$src" ]]; then
    return
  fi

  if [[ -L "$dest" || -e "$dest" ]]; then
    move_to_backup "$dest"
  fi

  echo "➡️  $src → $dest"
  mkdir -p "${dest:h}"
  ln -s "$src" "$dest"
}

include() {
  local src="$1" dest="$2" short="${1/#$HOME\//~/}" text

  case "$dest" in
    */.gitconfig) text=$'[include]\n\tpath = '"$short" ;;
    */CLAUDE.md) text="@${short// /\\ }" ;;
    *) text="source \"${src/#$HOME\//\$HOME/}\"" ;;
  esac

  if [[ -L "$dest" || ( -e "$dest" && ! -f "$dest" ) ]]; then
    move_to_backup "$dest"
  fi

  if [[ ! -e "$dest" ]]; then
    echo "🆕 $dest を作成します。"
    mkdir -p "${dest:h}"
    (umask 077 && printf '%s\n' "$text" > "$dest")
    return
  fi

  # 親フォルダがリポジトリへのリンクの場合
  if [[ "$dest" -ef "$src" ]]; then
    return
  fi

  # [include] は他の設定にもあるため、最後の行だけで判断する
  if grep -qxF -- "${text##*$'\n'}" "$dest"; then
    return
  fi

  echo "✏️  $dest に、共通の設定を読み込む記述を加えます。元の内容は $BACKUP_DIR にコピーします。"
  mkdir -p "$BACKUP_DIR"
  cp -p "$dest" "$BACKUP_DIR/"
  { printf '%s\n\n' "$text"; cat "$BACKUP_DIR/${dest:t}"; } > "$dest"
}

confirm_replacement

"$DOTFILES_DIR/install_packages.sh"

# 端末固有の設定の置き場所。リポジトリには入れず、本人だけが読めるようにする
if [[ ! -e "$HOME/.gitconfig.local" && ! -L "$HOME/.gitconfig.local" ]]; then
  echo "🆕 $HOME/.gitconfig.local を作成します。"
  (umask 077 && : > "$HOME/.gitconfig.local")
fi

for dir in "$HOME/.zsh" "$HOME/.emacs.d"; do
  if [[ ! -e "$dir" && ! -L "$dir" ]]; then
    echo "🆕 $dir を作成します。"
    (umask 077 && mkdir "$dir")
  fi
done

for dest in ${(ok)LINKS}; do
  link "${LINKS[$dest]}" "$dest"
done
for dest in ${(ok)INCLUDES}; do
  include "${INCLUDES[$dest]}" "$dest"
done

# borders は導入するとすぐに起動するため、設定をリンクした後に実行する
"$DOTFILES_DIR/install_apps.sh"

echo "✅ 設定が完了しました！"

if git config --file "$HOME/.gitconfig" --get-regexp '^user\.(name|email)$' > /dev/null; then
  echo "⚠️  ~/.gitconfig の user.name と user.email は、個人用の設定より優先されます。~/.gitconfig.local へ移してください。"
fi

for file in "$HOME"/.emacs(|.el|.elc)(N-.); do
  echo "⚠️  $file があるため、emacs は ~/.emacs.d/init.el を読み込みません。必要な設定を ~/.emacs.d/custom.el へ移し、$file を削除してください。"
done
