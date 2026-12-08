# 導入・更新・削除

## 1. パッケージを選ぶ

Releasesから必要なMODのZIPをすべて展開します。ゲーム本体は別途必要です。Windows PowerShell 5.1で動作し、導入にPythonや画像編集ソフトは不要です。ゲームとランチャーを終了してください。

例のゲームパスは自分の環境に置き換えてください。展開したMODフォルダーでPowerShellを開きます。

## 2. 本編版

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1 -GamePath "C:\Program Files (x86)\Steam\steamapps\common\Brigand"
```

既定の対象は`BRIGAND - OAXACA`です。別言語や独自の日本語化ストーリーを使う場合は、実際のAssetsフォルダー名を`-AssetSet`で指定します。指定したストーリーだけに導入します。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1 -GamePath "C:\Program Files (x86)\Steam\steamapps\common\Brigand" -AssetSet "BRIGAND - OAXACA (JA)"
```

`(JA)`は指定例で、自動で日本語版を作るものではありません。

## 3. DLC版

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-DLC.ps1 -GamePath "C:\Program Files (x86)\Steam\steamapps\common\Brigand"
```

インストール済みのDLCストーリー・言語版だけを対象にします。本編はこのコマンドの対象外です。個別導入なら`Install.ps1`に`-AssetSet "BRIGAND - PANAMA"`などを指定します。元がPNGの画像はPNGのまま選択します。

## 4. PANAMA本編主人公版（任意）

DLC版の後に導入できます。英語版だけなら`Install.ps1`、英語・中国語両方なら次を実行します。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-All.ps1 -GamePath "C:\Program Files (x86)\Steam\steamapps\common\Brigand"
```

PANAMA以外は指定できません。原版、DLC版1.2.0/1.2.1の画像を認識し、導入直前の状態をバックアップします。

## 更新・再導入

- 同じ画像版の再実行は導入済みとして確認します。
- 更新ファイルを既存の展開先へ入れる場合、`State`と`Backups`は残します。
- 別フォルダーへ再展開した場合は、元の展開先を使ってください。DLC版は`Recover-Installation.ps1`で、検証済みの管理記録とバックアップを引き継げます。
- 3ホール版など画像が異なる旧版から移行する場合、旧版のスクリプトで削除してから導入します。
- PANAMA本編主人公版の導入後に、下層のDLC版でPANAMAを再導入・削除しないでください。まず上層のPANAMA版を削除します。

## 削除・復元

導入した展開先で、同じゲームパス・AssetSetを指定します。

| 導入したもの | 削除スクリプト |
|---|---|
| 本編、DLC個別、PANAMA英語版 | `Uninstall.ps1` |
| DLC一括 | `Uninstall-DLC.ps1` |
| PANAMA両言語 | `Uninstall-All.ps1` |

既存画像を元のバイト列へ復元し、今回追加した画像だけを削除します。今回作った空フォルダーも削除します。バックアップは残します。原版へ直接導入した場合は原版、DLC版へPANAMAを重ねた場合は直前のDLC版に戻ります。

状態確認は`Status.ps1`です。ゲームパスと、必要なら同じ`-AssetSet`を指定します。途中終了時もStateとBackupsを保持してUninstallを実行すると復旧できます。後から手動編集した画像は上書きせず停止します。
