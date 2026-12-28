# dotfiles

複数の Mac で共用する設定ファイルです。共通の設定をこのリポジトリに、端末固有の設定を各 Mac のファイルに分けて置きます。

## 新しい Mac での手順

1. [Homebrew](https://brew.sh) を入れ、表示される案内に従って PATH を通す。
2. HTTPS でクローンする。

   ```sh
   git clone https://github.com/mtsd/dotfiles.git ~/Dev/github/dotfiles
   ```

3. セットアップする。

   ```sh
   ~/Dev/github/dotfiles/install.sh
   ```

4. 必要な[固有設定](#端末固有の設定)を書き、ターミナルを開き直す。
5. 使われるメールアドレスを、リポジトリの中で確認する。

   ```sh
   git config user.email
   ```

## git の名前とメールアドレス

既定は個人用の名前とメールアドレスです。別のメールアドレスを既定にする Mac では、`~/.gitconfig.local` に書きます。

```ini
[user]
	email = you@example.com
```

その場合も、`~/Dev/github/` の配下では個人用の設定（`~/.gitconfig-main`）が優先されます。個人のリポジトリは `~/Dev/github/` に置きます。

## git のエディタ

git のエディタは emacs です。emacs がない Mac では、`~/.gitconfig.local` で変更します。

```ini
[core]
	editor = vim
```

## install.sh がすること

- 最初に `install_packages.sh` を呼び出し、Homebrew の git、lv、curl のうち、入っていないものを入れる。失敗した場合は、リンクなどを作らずに終了する。
- `dot.*` のうち対象のファイルを、`~/.zshrc` のような名前でホームにリンクする（一覧は `install.sh` の `DOTFILES`）。
- Claude Code のスキル `claude/skills/chief-of-staff/` を、`~/.claude/skills/chief-of-staff` にリンクする。他のスキルには触らない。
- 同じ名前のファイルやフォルダ、別の場所へのリンクがあれば、`~/dotfiles_backup_日時/` に退避する。
- `~/.zshenv.local`、`~/.gitconfig.local`、`~/.zsh/` がなければ作る。あれば触らない。

何度実行しても、すでに済んでいるものは変わりません。`install_packages.sh` は単独でも実行できます。

## リポジトリに入れるもの、入れないもの

- **入れる:** どの Mac でも使う設定。ツールがない Mac でもエラーにならないように書く。
- **入れない:** 認証情報、会社に関する情報、その Mac だけで使うツールやパスの設定。

このリポジトリは公開です。`~/.zshrc` や `~/.gitconfig` はリポジトリへのリンクなので、ツールによる自動追記や `git config --global` の変更もここの差分になります。コミット前に `git diff` を確認し、固有の内容は次の場所へ移します。

## 端末固有の設定

| 場所 | 書くもの | 読み込まれるタイミング |
|---|---|---|
| `~/.zsh/*.zsh` | 通常の zsh 設定 | `~/.zshrc` の最後 |
| `~/.zshenv.local` | 補完の初期化より前に必要な設定（`fpath` など）、スクリプトでも使う環境変数 | `~/.zshenv` の最後 |
| `~/.gitconfig.local` | メールアドレス、認証などの git 設定 | ディレクトリ別の設定の直前 |

## install.sh の対象外の設定

使う場合は、手動でリンクまたはコピーします。

| ファイル | 配置先 |
|---|---|
| `config.ghostty` | `~/.config/ghostty/config.ghostty` |
| `herdr/config.toml` | `~/.config/herdr/config.toml` |
| `dot.tmux.conf` | `~/.tmux.conf` |
| `zsh/functions/_npm` | `~/.zsh/functions/_npm` |

`dot.emacs`、`dot.gemrc`、`dot.irbrc` は、内容が古く今の環境では正しく動かないため、修正するまで対象から外しています。
