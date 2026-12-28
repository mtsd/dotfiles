# chief-of-staff

Claude Code を Chief of Staff として動かし、herdr 上のワーカーエージェントに作業を任せるスキル。
動作の決まりは [SKILL.md](SKILL.md) にある。

## 必要なもの

| ツール | 用途 |
|---|---|
| [herdr](https://herdr.dev) | ワーカーの起動・監視 |
| Claude Code | Chief of Staff とワーカーの本体 |
| herdr の Claude 連携 | セッションの情報を herdr に伝える |
| python3 | Claude 連携が内部で使う。ないとエラーも出ずに連携が動かない |
| git | worktree で作業場所を分けるときに使う |

ターミナルは何でもよい。herdr 0.8.0、Claude Code 2.1.358 の環境で作成した。

## セットアップ

1. herdr を入れる: `brew install herdr`
2. Claude Code を入れて、ログインする
3. Claude 連携を入れる: `herdr integration install claude`
4. `herdr integration status` で `claude: current` と出ることを確認する
5. [dotfiles](https://github.com/mtsd/dotfiles) をクローンし、`install.sh` を実行する。このフォルダーが `~/.claude/skills/chief-of-staff` にリンクされる
6. `~/.claude/CLAUDE.md` に、worktree の決まりを書く。このファイルは dotfiles の管理外なので、Mac ごとに必要になる
   - 元のリポジトリと同じ親ディレクトリの下に作る
   - `.env` や依存パッケージなど、git で管理していないファイルを確認する
   - 削除は、マージ後に了承を得て行う

## 使い方

1. `herdr` を起動し、その中で `claude` を開く
2. `/chief-of-staff` を実行する
3. 任せたい作業を伝える

セッションを閉じても、新しいセッションで `/chief-of-staff` を実行すれば、タスク一覧をもとに管理を再開する。

## タスク一覧

`~/.claude/chief-of-staff/tasks.md` に保存する。なければスキルが作る。
業務の内容が入るため、マシンごとに持ち、リポジトリには入れない。
