# dotfiles

複数の Mac で共用する設定ファイルである。
共通の設定はこのリポジトリで管理し、端末固有の設定は各 Mac のファイルに分けて管理する。

## 新しい Mac での手順

1. [Homebrew](https://brew.sh) をインストールし、表示される案内に従って PATH を通す。
2. HTTPS でクローンする。

   ```sh
   git clone https://github.com/mtsd/dotfiles.git ~/Dev/github/dotfiles
   ```

3. セットアップを実行する。

   ```sh
   ~/Dev/github/dotfiles/install.sh
   ```

4. 必要な[固有設定](#端末固有の設定)を記載し、ターミナルを開き直す。
5. 適用されるメールアドレスを、リポジトリの中で確認する。

   ```sh
   git config user.email
   ```

## git の名前とメールアドレス

既定は個人用の名前とメールアドレスである。
別のメールアドレスを既定にする Mac では、`~/.gitconfig.local` に記載する。

```ini
[user]
	email = you@example.com
```

その場合も、`~/Dev/github/` の配下では個人用の設定（`~/.gitconfig-main`）が優先される。
個人のリポジトリは `~/Dev/github/` に配置する。

## git のエディタ

git のエディタは emacs である。emacs がない Mac では、`~/.gitconfig.local` で変更する。

```ini
[core]
	editor = vim
```

## install.sh の処理内容

- 最初に `install_packages.sh` を呼び出し、
  Homebrew の git、lv、curl のうち、未導入のものをインストールする。
  失敗した場合は、リンクなどを作成せずに終了する。
- `dot.*` のうち対象のファイルを、
  `~/.zshrc` のような名前でホームにリンクする（一覧は `install.sh` の `DOTFILES`）。
- Claude Code の全プロジェクト共通の指示 `claude/CLAUDE.md` を、
  `~/.claude/CLAUDE.md` にリンクする。
- Claude Code のスキル `claude/skills/chief-of-staff/` を、
  `~/.claude/skills/chief-of-staff` にリンクする。
  他のスキルは変更しない。
- 同じ名前のファイルやフォルダ、別の場所へのリンクがある場合は、
  `~/dotfiles_backup_日時/` に退避する。
- `~/.zshenv.local`、`~/.gitconfig.local`、`~/.zsh/` がない場合は作成する。
  すでにある場合は変更しない。

繰り返し実行しても、処理済みのものは変わらない。`install_packages.sh` は単独でも実行できる。

## リポジトリに含めるもの、含めないもの

- **含めるもの:** どの Mac でも使用する設定。ツールがない Mac でもエラーにならないように記述する。
- **含めないもの:** 認証情報、会社に関する情報、その Mac だけで使用するツールやパスの設定。

このリポジトリは公開されている。
`~/.zshrc` や `~/.gitconfig` はリポジトリへのリンクであり、
ツールによる自動追記や `git config --global` の変更もここの差分になる。
コミット前に `git diff` を確認し、
固有の内容は[端末固有の設定](#端末固有の設定)に示す場所へ移す。

`~/.claude/CLAUDE.md` もリポジトリへのリンクである。
全プロジェクト共通の指示を記載するファイルであり、
内容は公開されるため、会社や端末に固有の指示は含めない。

## 端末固有の設定

| 場所 | 記載する内容 | 読み込まれるタイミング |
|---|---|---|
| `~/.zsh/*.zsh` | 通常の zsh 設定 | `~/.zshrc` の最後 |
| `~/.zshenv.local` | 補完の初期化より前に必要な設定（`fpath` など）、スクリプトでも使用する環境変数 | `~/.zshenv` の最後 |
| `~/.gitconfig.local` | メールアドレス、認証などの git 設定 | ディレクトリ別の設定の直前 |

## install.sh の対象外の設定

使用する場合は、手動でリンクまたはコピーする。

| ファイル | 配置先 |
|---|---|
| `config.ghostty` | `~/.config/ghostty/config.ghostty` |
| `herdr/config.toml` | `~/.config/herdr/config.toml` |
| `dot.tmux.conf` | `~/.tmux.conf` |
| `zsh/functions/_npm` | `~/.zsh/functions/_npm` |

`dot.emacs`、`dot.gemrc`、`dot.irbrc` は、
内容が古く現在の環境では正しく動作しないため、修正するまで対象外とする。
