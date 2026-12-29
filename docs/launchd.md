# launchd

`launchd/` は、Xcode の古いアーカイブを定期的に削除する launchd の設定である。導入のコマンドでは登録されない。

`~/Library/Developer/Xcode/Archives` にある、最終更新から30日を過ぎたアーカイブを、確認なしで完全に削除する。
削除は、毎月1日の3時に加え、登録した時点とログイン時にも実行される。

必要な Mac だけで、残すアーカイブがないことを確かめてから、手動で配置して登録する。

```sh
name=com.github.mtsd.xcode-archives-cleaner
mkdir -p ~/.launchd ~/Library/LaunchAgents
cp ~/.local/share/dotfiles/launchd/$name.sh ~/.launchd/
cp ~/.local/share/dotfiles/launchd/$name.plist ~/Library/LaunchAgents/
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/$name.plist
```

登録を解除する場合は、次のコマンドを実行し、配置した2つのファイルを削除する。

```sh
launchctl bootout gui/$(id -u)/com.github.mtsd.xcode-archives-cleaner
```
