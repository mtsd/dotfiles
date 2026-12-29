# dotfiles

複数の Mac で共用する設定ファイルである。
共通の設定はこのリポジトリで管理し、端末固有の設定は各 Mac のファイルに分けて管理する。

## 導入と更新

次のコマンドを実行する。更新も同じコマンドで行う。

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/mtsd/dotfiles/master/install.sh)"
```

リポジトリは `~/.local/share/dotfiles` に置かれる。

初回は、続けて次の作業を行う。

1. 必要な[端末固有の設定](docs/local-settings.md)を記載し、ターミナルを開き直す。
2. 適用される[メールアドレス](docs/local-settings.md#git-の名前とメールアドレス)を、作業するリポジトリの中で確認する。

   ```sh
   git config user.email
   ```

## 注意事項

- 既存の `~/.zshrc`、`~/.zshenv`、`~/.gitconfig`、`~/.claude/CLAUDE.md` の内容は残る。固有の設定を先に移す必要はない。
- 既存の内容が効かなくなる置き換えがある場合は、一覧を表示し、続けるかどうかを確認する。対話できない環境では停止する。
- 変更または置き換えの前の内容は、`~/dotfiles_backup_日時/` に残る。
- 未コミットの変更や未 push のコミットがある場合、master 以外のブランチの場合は、更新せずに停止する。
- ツールの導入に失敗しても、設定は適用される。原因を解消してから、同じコマンドを再実行する。

## 構成

| 場所 | 内容 |
|---|---|
| [`Brewfile`](Brewfile) | Homebrew で導入するものの一覧 |
| [`home/`](home) | ホームの同じ場所にリンクするファイル |
| [`shared/`](shared) | ホームのファイルから読み込む共通の設定 |
| [`claude/`](claude) | Claude Code の共通の指示とスキル |
| [`launchd/`](launchd) | 必要な Mac だけで、手動で登録する定期処理 |

## ドキュメント

- [運用](docs/operations.md): 設定の編集と反映、設定やツールの追加、リポジトリに含めるもの
- [端末固有の設定](docs/local-settings.md): 記載する場所、git の名前とメールアドレス
- [launchd](docs/launchd.md): Xcode の古いアーカイブの定期削除
