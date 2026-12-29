#!/bin/zsh -f
# -f は、これから書き換える ~/.zshenv を読み込まないために付ける
set -eu

DOTFILES_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

echo "🔧 Installing dotfiles from: $DOTFILES_DIR"

# リンク先 → リンク元
typeset -A LINKS

# 履歴やログが保存されるフォルダもあるため、フォルダごとではなくファイル単位でリンクする。
# 不要なファイルは git の無視設定（home/.gitignore を含む）で除く
home_files="$(git -C "$DOTFILES_DIR" ls-files -z --cached --others --exclude-standard -- home)"
for file in ${(0)home_files}; do
  if [[ -e "$DOTFILES_DIR/$file" ]]; then
    LINKS[$HOME/${file#home/}]="$DOTFILES_DIR/$file"
  fi
done

# 他のスキルに触らないよう、スキルのフォルダ単位でリンクする
for skill in "$DOTFILES_DIR"/claude/skills/*(N/); do
  LINKS[$HOME/.claude/skills/${skill:t}]="$skill"
done

# ツールが書き込むファイルは、リンクせずに共通の設定を読み込む。読み込み元 → 共通の設定
typeset -A INCLUDES=(
  "$HOME/.zshenv" "$DOTFILES_DIR/shared/zshenv"
  "$HOME/.zshrc" "$DOTFILES_DIR/shared/zshrc"
  "$HOME/.gitconfig" "$DOTFILES_DIR/shared/gitconfig"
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
  echo "   必要な設定は、docs/local-settings.md に示す場所へ移してください。"

  if [[ ! -t 0 ]]; then
    echo "❌ 対話できないため、中止しました。上の一覧にあるものは変更していません。" >&2
    exit 1
  fi
  printf '続けますか？ [y/N] '
  read -r reply || true
  if [[ "$reply" != [yY] && "$reply" != [yY][eE][sS] ]]; then
    echo "中止しました。上の一覧にあるものは変更していません。"
    exit 1
  fi
}

# 別のフォルダにある同じ名前のファイルが上書きし合わないよう、ホームからの相対パスを保つ
backup_path() {
  local backup="$BACKUP_DIR/${1#$HOME/}"
  mkdir -p "${backup:h}"
  print -r -- "$backup"
}

move_to_backup() {
  echo "⚠️  $1 が既に存在します。$BACKUP_DIR にバックアップします。"
  mv "$1" "$(backup_path "$1")"
}

# 新しく作るフォルダには端末固有の設定や履歴も保存されるため、本人だけが読めるようにする
make_parent() {
  (umask 077 && mkdir -p "${1:h}")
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
  make_parent "$dest"
  ln -s "$src" "$dest"
}

include_text() {
  local src="$1" dest="$2" short="${1/#$HOME\//~/}"

  case "$dest" in
    */.gitconfig) print -r -- $'[include]\n\tpath = '"$short" ;;
    */CLAUDE.md) print -r -- "@${short// /\\ }" ;;
    *) print -r -- "source \"${src/#$HOME\//\$HOME/}\"" ;;
  esac
}

include() {
  local src="$1" dest="$2" text backup
  text="$(include_text "$src" "$dest")"

  if [[ -L "$dest" || ( -e "$dest" && ! -f "$dest" ) ]]; then
    move_to_backup "$dest"
  fi

  if [[ ! -e "$dest" ]]; then
    echo "🆕 $dest を作成します。"
    make_parent "$dest"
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
  backup="$(backup_path "$dest")"
  cp -p "$dest" "$backup"
  { printf '%s\n\n' "$text"; cat "$backup"; } > "$dest"
}

# 設定ファイルをルートの dot.* などに置いていた、以前の構成からの移行。
# すべての Mac で一度 setup.sh を実行した後は、この関数と呼び出しを削除できる。
# リポジトリの更新でリンク切れになった設定を戻すだけで、失われる内容はないため、
# 置き換えの確認より前に実行し、確認で中止しても共通の設定が効くようにする
migrate_old_layout() {
  local src dest old new line newline backup

  for dest in ${(ok)LINKS} ${(ok)INCLUDES}; do
    src="${LINKS[$dest]:-${INCLUDES[$dest]:-}}"
    if [[ -L "$dest" && ! -e "$dest" && "$(readlink "$dest")" == "$DOTFILES_DIR"/* ]]; then
      echo "🔁 $src → $dest"
      ln -sfn "$src" "$dest"
    fi
  done

  for dest in "$HOME/.zshenv" "$HOME/.zshrc" "$HOME/.gitconfig"; do
    [[ -f "$dest" && ! -L "$dest" ]] || continue
    old="$(include_text "$DOTFILES_DIR/dot${dest:t}" "$dest")"
    new="$(include_text "${INCLUDES[$dest]}" "$dest")"
    old="${old##*$'\n'}"
    new="${new##*$'\n'}"
    grep -qxF -- "$old" "$dest" || continue

    echo "🔁 $dest の、共通の設定を読み込む行を書き換えます。元の内容は $BACKUP_DIR にコピーします。"
    backup="$(backup_path "$dest")"
    cp -p "$dest" "$backup"
    if grep -qxF -- "$new" "$backup"; then
      new=""
    fi
    newline=$'\n'
    while [[ -n "$newline" ]]; do
      IFS= read -r line || newline=""
      if [[ "$line" == "$old" ]]; then
        [[ -n "$new" ]] || continue
        line="$new"
        new=""
      fi
      printf '%s' "$line$newline"
    done < "$backup" > "$dest"
  done
}

install_packages() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "⏭️  macOS ではないため、Brewfile の導入を飛ばします。"
    return
  fi

  if ! command -v brew > /dev/null; then
    echo "❌ Homebrew が見つかりません。https://brew.sh の手順で入れ、PATH を通してください。" >&2
    return 1
  fi

  brew bundle install --no-upgrade --file="$DOTFILES_DIR/Brewfile"
}

warn_ineffective_settings() {
  local file

  if git config --file "$HOME/.gitconfig" --get-regexp '^user\.(name|email)$' > /dev/null; then
    echo "⚠️  ~/.gitconfig の user.name と user.email は、個人用の設定より優先されます。~/.gitconfig.local へ移してください。"
  fi

  for file in "$HOME"/.emacs(|.el|.elc)(N-.); do
    echo "⚠️  $file があるため、emacs は ~/.emacs.d/init.el を読み込みません。必要な設定を ~/.emacs.d/custom.el へ移し、$file を削除してください。"
  done
}

migrate_old_layout
confirm_replacement

# git は読み込むファイルがなくても警告しないため、書く場所が分かるように作っておく
if [[ ! -e "$HOME/.gitconfig.local" && ! -L "$HOME/.gitconfig.local" ]]; then
  echo "🆕 $HOME/.gitconfig.local を作成します。"
  (umask 077 && : > "$HOME/.gitconfig.local")
fi

for dest in ${(ok)LINKS}; do
  link "${LINKS[$dest]}" "$dest"
done
for dest in ${(ok)INCLUDES}; do
  include "${INCLUDES[$dest]}" "$dest"
done

# 導入と同時に起動するツールが設定を読めるよう、リンクした後に実行する
packages_installed=true
install_packages || packages_installed=false

warn_ineffective_settings

if [[ "$packages_installed" == false ]]; then
  echo "⚠️  設定は完了しましたが、Brewfile に導入できなかったものがあります。原因を解消してから、次のコマンドを再実行してください。" >&2
  echo "   ${(q-)DOTFILES_DIR}/scripts/setup.sh" >&2
  exit 1
fi

echo "✅ 設定が完了しました！"
