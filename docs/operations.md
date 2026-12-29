# 運用

## 編集と反映

共通の設定を変更するときは、`~/.local/share/dotfiles` にあるファイルを編集する。
`~/.zshrc` や `~/.gitconfig` などに書いた内容は、その Mac だけの設定になり、リポジトリの差分にはならない。
一方、`home/` のファイルはホームからリンクされるため、ツールの画面で変更した設定もリポジトリの差分になる。

1. `git -C ~/.local/share/dotfiles diff` で差分を確認する。
2. コミットして push する。
3. 他の Mac では、[導入と同じコマンド](../README.md#導入と更新)で反映する。

クローンは master のままにし、大きな変更は `git worktree` で別のフォルダに分けて行う。
未コミットの変更や未 push のコミットが残っている間は、導入と同じコマンドによる更新は停止する。

HTTPS でクローンされるため、push する Mac では、origin を SSH の URL に変更する。

```sh
git -C ~/.local/share/dotfiles remote set-url origin git@github.com:mtsd/dotfiles.git
```

編集した内容を手元で適用する場合や、`install.sh` を使わずに導入する場合は、次のコマンドを実行する。

```sh
~/.local/share/dotfiles/scripts/setup.sh
```

## 設定やツールの追加

ツールは、`Brewfile` に1行加える。
自動起動するものには `start_service: true` を、外部の tap にあるものには、tap を含む名前と `trusted: true` を付ける。
導入済みのものは更新されないため、更新は `brew upgrade` で行う。

設定ファイルは、ホームからの相対パスと同じ場所で `home/` に置く。
たとえば `~/.config/foo/config` は、`home/.config/foo/config` に置く。
スクリプトの変更は必要ない。

ツールの自動追記などで、端末ごとに内容が変わるファイルは `home/` に置かない。
共通の部分だけを `shared/` に置き、`scripts/setup.sh` の `INCLUDES` に加える。

Claude Code のスキルは、`claude/skills/` にフォルダごと置く。

追加した後は `scripts/setup.sh` を実行し、適用されることを確認してからコミットする。

設定やツールをリポジトリから削除しても、各 Mac に残ったリンクやツールは削除されない。必要に応じて手動で削除する。

## リポジトリに含めるもの、含めないもの

- **含めるもの:** どの Mac でも使用する設定。ツールがない Mac でもエラーにならないように記述する。
- **含めないもの:** 認証情報、会社に関する情報、その Mac だけで使用するツールやパスの設定。

このリポジトリは公開されている。
コミット前に `git diff` を確認し、固有の内容は[端末固有の設定](local-settings.md)に示す場所へ移す。
`claude/CLAUDE.md` は全プロジェクト共通の指示を記載するファイルであり、会社や端末に固有の指示は含めない。
