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

実行する前に、既存の `~/.zshrc` や `~/.gitconfig` などにある固有設定を、[端末固有の設定](#端末固有の設定)に示す場所へ移す。
以前に別の場所へクローンし、そこにリンクしている Mac では、そのクローンにある未コミットの変更も確認する。
リンク先が `~/.local/share/dotfiles` に切り替わり、以前のクローンの変更は反映されなくなる。

リンクではない既存のファイルやフォルダを置き換える場合は、一覧を表示し、続けるかどうかを確認する。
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

ホームの設定ファイルは `~/.local/share/dotfiles` へのリンクであり、直接編集すると、このクローンの差分になる。
ツールによる自動追記や `git config --global` の変更も同様である。

1. `git -C ~/.local/share/dotfiles diff` で差分を確認する。
2. 共通の内容はコミットして push し、固有の内容は[端末固有の設定](#端末固有の設定)に示す場所へ移す。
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

## setup.sh の処理内容

- 置き換える対象の中に、リンクではない既存のファイルやフォルダがある場合は、一覧を表示して続けるかどうかを確認する。
  既定は中止であり、中止した場合は既存の設定を変更しない。
- `install_packages.sh` を呼び出し、Homebrew の git、lv、curl のうち、未導入のものをインストールする。
  失敗した場合は、リンクなどを作成せずに終了する。
- `dot.*` のうち対象のファイルを、`~/.zshrc` のような名前でホームにリンクする（一覧は `setup.sh` の `DOTFILES`）。
- Claude Code の全プロジェクト共通の指示 `claude/CLAUDE.md` を、`~/.claude/CLAUDE.md` にリンクする。
- Claude Code のスキル（`claude/skills/` 配下の各フォルダ）を、`~/.claude/skills/` にリンクする。
  リポジトリにない他のスキルは変更しない。
- 同じ名前のファイルやフォルダ、別の場所へのリンクがある場合は、`~/dotfiles_backup_日時/` に退避する。
- `~/.zshenv.local`、`~/.gitconfig.local`、`~/.zsh/` がない場合は作成する。
  すでにある場合は変更しない。

繰り返し実行しても、処理済みのものは変わらない。`install_packages.sh` は単独でも実行できる。

## リポジトリに含めるもの、含めないもの

- **含めるもの:** どの Mac でも使用する設定。ツールがない Mac でもエラーにならないように記述する。
- **含めないもの:** 認証情報、会社に関する情報、その Mac だけで使用するツールやパスの設定。

このリポジトリは公開されている。
コミット前に `git diff` を確認し、固有の内容は[端末固有の設定](#端末固有の設定)に示す場所へ移す。

`~/.claude/CLAUDE.md` もリポジトリへのリンクである。
全プロジェクト共通の指示を記載するファイルであり、内容は公開されるため、会社や端末に固有の指示は含めない。

## 端末固有の設定

| 場所 | 記載する内容 | 読み込まれるタイミング |
|---|---|---|
| `~/.zsh/*.zsh` | 通常の zsh 設定 | `~/.zshrc` の最後 |
| `~/.zshenv.local` | 補完の初期化より前に必要な設定（`fpath` など）、スクリプトでも使用する環境変数 | `~/.zshenv` の最後 |
| `~/.gitconfig.local` | メールアドレス、認証などの git 設定 | ディレクトリ別の設定の直前 |

## setup.sh の対象外の設定

使用する場合は、手動でリンクまたはコピーする。

| ファイル | 配置先 |
|---|---|
| `config.ghostty` | `~/.config/ghostty/config.ghostty` |
| `herdr/config.toml` | `~/.config/herdr/config.toml` |
| `dot.tmux.conf` | `~/.tmux.conf` |
| `zsh/functions/_npm` | `~/.zsh/functions/_npm` |

`dot.emacs`、`dot.gemrc`、`dot.irbrc` は、内容が古く現在の環境では正しく動作しないため、修正するまで対象外とする。
