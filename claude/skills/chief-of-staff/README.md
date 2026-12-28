# chief-of-staff

Claude Code を Chief of Staff として動作させ、herdr 上のワーカーエージェントに作業を任せるスキルである。
動作の決まりは [SKILL.md](SKILL.md) に記載している。

## 必要なもの

| ツール | 用途 | 動作確認済みのバージョン |
|---|---|---|
| [herdr](https://herdr.dev) | ワーカーの起動・監視 | 0.8.0 |
| Claude Code | Chief of Staff とワーカーの本体 | 2.1.358 |
| herdr の Claude 連携 | セッションの情報を herdr に伝達 | — |
| [Ghostty](https://ghostty.org) | ターミナル | — |

ターミナルの種類は問わず、Ghostty 以外も使用できる。

## セットアップ

1. herdr をインストールする: `brew install herdr`
2. Claude Code をインストールし、ログインする
3. Claude 連携をインストールする: `herdr integration install claude`
4. `herdr integration status` で `claude: current` と表示されることを確認する
5. [dotfiles](https://github.com/mtsd/dotfiles) をクローンし、`install.sh` を実行する。このフォルダーが `~/.claude/skills/chief-of-staff` にリンクされる
6. `~/.claude/CLAUDE.md` に、次の worktree の決まりを記載する。このファイルは dotfiles の管理外であり、Mac ごとに記載が必要である
   - 元のリポジトリと同じ親ディレクトリの下に作成する
   - `.env` や依存パッケージなど、git で管理していないファイルを確認する
   - 削除は、マージ後に了承を得て行う

## 使い方

1. `herdr` を起動し、その中で `claude` を起動する
2. `/chief-of-staff` を実行する
3. 任せる作業を伝える

セッションを閉じた場合も、新しいセッションで `/chief-of-staff` を実行すると、タスク一覧をもとに管理を再開する。

## タスク一覧

`~/.claude/chief-of-staff/tasks.md` に保存する。ファイルがない場合は、スキルが作成する。
業務の内容を含むため、マシンごとに保持し、リポジトリには含めない。
