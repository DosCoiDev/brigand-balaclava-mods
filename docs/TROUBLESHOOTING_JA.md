# よくある確認と復旧

## DEFAULTが変更されていない

正常です。ゲームは選択ストーリーのAssetsを優先し、ない画像だけDEFAULTから継承します。本編の確認先は`Assets/BRIGAND - OAXACA/Images/Textures`と`Images/Faces`です。独自ストーリーなら、そのAssets名を確認してください。

## 別のフォルダーへ再展開した場合

画像が導入済みでも、新しく展開したフォルダーには以前の`State`と`Backups`がありません。導入画像を原版としてバックアップすると復元できなくなるため、スクリプトは停止します。

最も簡単なのは、StateとBackupsがある元の展開先をそのまま管理用に使うことです。新しいZIPには個人の導入記録を含めません。

DLC版の場合は、同梱のRecover-Installation.ps1で引き継げます。ゲームとランチャーを終了し、新しいDLC展開先で実行します。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Recover-Installation.ps1 -SourcePackage "元のDLC展開先" -DestinationPackage "新しいDLC展開先" -GamePath "C:\Program Files (x86)\Steam\steamapps\common\Brigand"
```

元記録・両パッケージのマニフェスト・全対象画像・全原版バックアップを照合してから、管理情報だけをコピーします。ゲーム画像は書き込みません。完了後は新しい展開先から確認・削除できます。元のバックアップも保持します。この復旧ツールはDLC版用です。

## Unsupported original / another appearance mod

対象が想定原版と一致しない場合です。導入済みなのに別の展開先から実行した場合も該当します。元の展開先のStateとBackups、導入後に変更した画像、PANAMA本編主人公版などの上層MODを確認してください。ハッシュチェックを削除して強制上書きしないでください。

## Installed asset changed / edited after install

後から別MODや手作業で画像が変わっています。変更画像を別の場所に保存して、該当パッケージのPayloadを戻すか、上層の置換MODを先に削除してください。

## 導入・削除が途中で止まった

StateとBackupsを残したまま、同じ展開先・ゲームパス・AssetSetでUninstallを実行して復旧します。バックアップの欠損・不一致がある場合はそこで停止します。

## 反映されていないように見える

ゲームを終了してから導入し、再起動します。選択中のストーリー名と導入したAssetSetが一致するか確認してください。別言語・独自日本語版は別のAssets名になることがあります。Status.ps1で対象画像の一致を確認できます。実際に素顔や3穴が出る場合は、表示画面、ストーリー名、MOD種類、Statusの出力をIssueへ添えてください。Stateやバックアップ全体を公開する必要はありません。
