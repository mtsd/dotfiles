# dotfiles

複数の Mac で共用する設定ファイルである。
共通の設定はこのリポジトリで管理し、端末固有の設定は各 Mac のファイルに分けて管理する。

## 導入と更新

次のコマンドを実行する。更新も同じコマンドで行う。

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/mtsd/dotfiles/master/install.sh)"
```

Homebrew がない場合はインストールし、リポジトリを `~/.local/share/dotfiles` にクローンして、`setup.sh` を実行する。
クローンがすでにある場合は、最新の master に更新する。
未コミットの変更や未 push のコミットがある場合、master 以外のブランチの場合は、何も変更せずに停止する。

初回は、続けて次の作業を行う。

1. 必要な[固有設定](#端末固有の設定)を記載し、ターミナルを開き直す。
2. 適用されるメールアドレスを、作業するリポジトリの中で確認する。

   ```sh
   git config user.email
   ```

### 既存の Mac での注意

既存の `~/.zshrc`、`~/.zshenv`、`~/.gitconfig`、`~/.claude/CLAUDE.md` の内容は残り、先頭に共通の設定を読み込む記述が加わる。
固有設定を先に移す必要はない。

以前のクローンへのリンクは、共通の設定を読み込む普通のファイルに置き換わる。
以前のクローンにある未コミットの変更は反映されなくなるため、実行する前に確認する。

既存の内容が効かなくなる置き換えがある場合は、一覧を表示し、続けるかどうかを確認する。
対話できない環境では、既存の設定を変更せずに停止する。

### 手動で行う場合

[Homebrew](https://brew.sh) をインストールし、PATH を通してから実行する。

```sh
# 導入
git clone https://github.com/mtsd/dotfiles.git ~/.local/share/dotfiles
~/.local/share/dotfiles/setup.sh

# 更新
git -C ~/.local/share/dotfiles pull --ff-only
~/.local/share/dotfiles/setup.sh
```

## 編集と更新

共通の設定を変更するときは、`~/.local/share/dotfiles` にあるファイルを編集する。
`~/.zshrc` や `~/.gitconfig` などに書いた内容は、その Mac だけの設定になり、リポジトリの差分にはならない。

1. `git -C ~/.local/share/dotfiles diff` で差分を確認する。
2. コミットして push する。
3. 他の Mac では、導入と同じコマンドで反映する。

クローンは master のままにし、大きな変更は `git worktree` で別のフォルダに分けて行う。
未コミットの変更や未 push のコミットが残っている間は、導入と同じコマンドによる更新は停止する。

HTTPS でクローンされるため、push する Mac では、origin を SSH の URL に変更する。

```sh
git -C ~/.local/share/dotfiles remote set-url origin git@github.com:mtsd/dotfiles.git
```

## git の名前とメールアドレス

既定は個人用の名前とメールアドレスである。
別のメールアドレスを既定にする Mac では、`~/.gitconfig.local` に記載する。

```ini
[user]
	email = you@example.com
```

その場合も、`~/Dev/github/` の配下と、`~/.local/share/dotfiles` およびその worktree では、個人用の設定（`~/.gitconfig-main`）が優先される。
個人のリポジトリは `~/Dev/github/` に配置する。
`~/.gitconfig` に名前やメールアドレスを直接記載すると、個人用の設定より優先されるため、記載しない。

## setup.sh の処理内容

- 既存の内容が効かなくなる置き換えがある場合は、一覧を表示して続けるかどうかを確認する。
  対象は、リンクを作成する場所にあるファイルやフォルダと、共通の設定を読み込むファイルのうち、このリポジトリ以外へのリンクである。
  リンクを作成する場所にあるファイルの内容がリポジトリと完全に同じ場合は、確認の対象に含めない。
  既定は中止であり、中止した場合は既存の設定を変更しない。
- `install_packages.sh` を呼び出し、Homebrew の git、lv、curl のうち、未導入のものをインストールする。
  失敗した場合は、設定を変更せずに終了する。
- `~/.zshenv`、`~/.zshrc`、`~/.gitconfig`、`~/.claude/CLAUDE.md` の先頭に、共通の設定を読み込む記述を加える。
  ファイルがない場合は作成する。
- その他の `dot.*` のうち対象のファイルを、`~/.inputrc` のような名前でホームにリンクする（一覧は `setup.sh` の `DOTFILES`）。
- Claude Code のスキル（`claude/skills/` 配下の各フォルダ）を、`~/.claude/skills/` にリンクする。
  リポジトリにない他のスキルは変更しない。
- zsh の補完関数（`zsh/functions/` 配下の各ファイル）を、`~/.zsh/functions/` にリンクする。
  フォルダがない場合は作成し、リポジトリにない他のファイルは変更しない。
- Ghostty の設定（`config.ghostty`）を `~/.config/ghostty/config.ghostty` に、herdr の設定（`herdr/config.toml`）を `~/.config/herdr/config.toml` にリンクする。
  フォルダがない場合は作成し、フォルダ内の他のファイルは変更しない。
  herdr の画面で変更した設定は、リポジトリの差分になる。
- borders の設定（`borders/bordersrc`）を `~/.config/borders/bordersrc` にリンクする。
  フォルダがない場合は作成し、フォルダ内の他のファイルは変更しない。
- emacs の設定（`dot.emacs.d/init.el`）を `~/.emacs.d/init.el` にリンクする。
  フォルダ内の他のファイルは変更しない。
  `~/.emacs` がある場合、emacs はそちらを優先し、`init.el` を読み込まないため、その旨を表示する。
  `~/.emacs` は変更しない。
- 設定のリンクなどを終えた後に `install_apps.sh` を呼び出し、Ghostty、herdr、borders のうち、未導入のものを Homebrew でインストールする。
  Homebrew 以外で入れた Ghostty（`/Applications` または `~/Applications`）、herdr（`~/.local/bin` など）、borders も導入済みとみなし、変更しない。
  borders は、新しくインストールしたときだけ `brew services` で自動起動を登録する。
  失敗した場合は警告を表示し、残りの処理を続ける。
- 変更または置き換えの前に、元のファイル、フォルダ、リンクを `~/dotfiles_backup_日時/` に残す。
- `~/.gitconfig.local`、`~/.zsh/`、`~/.emacs.d/` がない場合は、本人だけが読める権限で作成する。
  すでにある場合は変更しない。

繰り返し実行しても、処理済みのものは変わらない。`install_packages.sh` と `install_apps.sh` は単独でも実行できる。

### herdr を Homebrew 版に切り替える場合

`~/.local/bin/herdr` がある Mac では、自動では切り替わらない。次の手順で切り替える。

1. Homebrew 版をインストールし、動作を確かめる。

   ```sh
   brew install herdr
   "$(brew --prefix)/bin/herdr" --version
   ```

2. 元の `~/.local/bin/herdr` を削除し、ターミナルを開き直す。

以後の更新は `brew upgrade herdr` で行う。

## リポジトリに含めるもの、含めないもの

- **含めるもの:** どの Mac でも使用する設定。ツールがない Mac でもエラーにならないように記述する。
- **含めないもの:** 認証情報、会社に関する情報、その Mac だけで使用するツールやパスの設定。

このリポジトリは公開されている。
コミット前に `git diff` を確認し、固有の内容は[端末固有の設定](#端末固有の設定)に示す場所へ移す。
`claude/CLAUDE.md` は全プロジェクト共通の指示を記載するファイルであり、会社や端末に固有の指示は含めない。

## 端末固有の設定

共通の設定より後に読み込まれ、同じ項目は固有の設定が優先される。
ツールによる自動追記や `git config --global` の変更も、これらのファイルに保存される。

| 場所 | 記載する内容 |
|---|---|
| `~/.zshrc` | 通常の zsh 設定 |
| `~/.zsh/*.zsh` | 通常の zsh 設定をファイルに分ける場合の置き場所。`~/.zshrc` の固有設定より前に、まとめて読み込まれる |
| `~/.zshenv` | 補完の初期化より前に必要な設定（`fpath` など）、スクリプトでも使用する環境変数 |
| `~/.gitconfig` | 名前とメールアドレスを除く git 設定（認証など） |
| `~/.gitconfig.local` | git の名前とメールアドレス。ディレクトリ別の個人用の設定が、これより優先される |
| `~/.emacs.d/custom.el` | その Mac だけで使用する emacs の設定。emacs の画面で変更した設定も、ここに保存される |
| `~/.claude/CLAUDE.md` | その Mac だけで使用する Claude Code への指示 |

先頭に共通の設定を読み込む記述があるファイルでは、その記述を残し、下に記載する。

## setup.sh の対象外の設定

`dot.launchd/` は、Xcode の古いアーカイブを定期的に削除する launchd の設定である。
`~/Library/Developer/Xcode/Archives` にある、最終更新から30日を過ぎたアーカイブを、確認なしで完全に削除する。
削除は、毎月1日の3時に加え、登録した時点とログイン時にも実行される。

必要な Mac だけで、残すアーカイブがないことを確かめてから、手動で配置して登録する。

```sh
name=com.github.mtsd.xcode-archives-cleaner
mkdir -p ~/.launchd ~/Library/LaunchAgents
cp ~/.local/share/dotfiles/dot.launchd/$name.sh ~/.launchd/
cp ~/.local/share/dotfiles/dot.launchd/$name.plist ~/Library/LaunchAgents/
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/$name.plist
```

登録を解除する場合は、次のコマンドを実行し、配置した2つのファイルを削除する。

```sh
launchctl bootout gui/$(id -u)/com.github.mtsd.xcode-archives-cleaner
```
