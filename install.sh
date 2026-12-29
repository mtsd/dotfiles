#!/bin/bash
#
# dotfiles の導入と更新
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/mtsd/dotfiles/master/install.sh)"

set -eu

stop() {
  echo "❌ $1" >&2
  exit 1
}

add_brew_to_path() {
  local dir
  command -v brew > /dev/null && return
  for dir in /opt/homebrew/bin /usr/local/bin; do
    if [ -x "$dir/brew" ]; then
      export PATH="$dir:$PATH"
      return
    fi
  done
  return 1
}

ensure_homebrew() {
  local installer
  if add_brew_to_path; then
    return
  fi
  echo "🍺 Homebrew をインストールします。"
  installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" ||
    stop "Homebrew のインストーラを取得できませんでした。"
  /bin/bash -c "$installer" || stop "Homebrew をインストールできませんでした。"
  add_brew_to_path || stop "インストールした Homebrew が見つかりません。"
}

update_clone() {
  local dir="$1" url branch changes ahead

  [ -e "$dir/.git" ] || stop "${dir} は mtsd/dotfiles のクローンではありません。別の場所へ移してから再実行してください。"

  url="$(git -C "$dir" config --get remote.origin.url)" || url=""
  case "${url%.git}" in
    https://github.com/mtsd/dotfiles | git@github.com:mtsd/dotfiles | ssh://git@github.com/mtsd/dotfiles) ;;
    *) stop "${dir} は mtsd/dotfiles のクローンではありません（origin: ${url:-なし}）。別の場所へ移してから再実行してください。" ;;
  esac

  branch="$(git -C "$dir" symbolic-ref --quiet --short HEAD)" || branch="なし"
  [ "$branch" = master ] || stop "${dir} が master ではありません（現在のブランチ: ${branch}）。"

  changes="$(git -C "$dir" status --porcelain --untracked-files=normal)" || stop "${dir} の状態を確認できませんでした。"
  [ -z "$changes" ] || stop "${dir} に未コミットの変更があります。コミットして push するか、端末固有の設定へ移してから再実行してください。
${changes}"

  git -C "$dir" fetch --quiet origin master || stop "更新を取得できませんでした。"
  ahead="$(git -C "$dir" rev-list --count FETCH_HEAD..HEAD)" || stop "${dir} の状態を確認できませんでした。"
  [ "$ahead" = 0 ] || stop "${dir} に、GitHub の master にないコミットが ${ahead} 件あります。push してから再実行してください。"

  git -C "$dir" merge --quiet --ff-only FETCH_HEAD || stop "${dir} を更新できませんでした。"
}

main() {
  local dir="$HOME/.local/share/dotfiles"

  if [ "$(uname -s)" = Darwin ]; then
    ensure_homebrew
  fi

  # macOS の /usr/bin/git は、開発ツールがなくても存在するため、実行して確かめる
  git --version > /dev/null 2>&1 ||
    stop "git が見つかりません。インストールしてから再実行してください（macOS では xcode-select --install）。"

  if [ -e "$dir" ] || [ -L "$dir" ]; then
    echo "🔄 ${dir} を更新します。"
    update_clone "$dir"
  else
    echo "📥 ${dir} にクローンします。"
    git clone --quiet --branch master https://github.com/mtsd/dotfiles.git "$dir" || stop "クローンできませんでした。"
  fi

  "$dir/scripts/setup.sh"
}

main "$@"
