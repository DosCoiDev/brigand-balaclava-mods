# 本編2ホール版 1.1.1

13 DDS + 13 BMP。Windows PowerShell 5.1対応、Python不要です。

ゲームとランチャーを終了し、このZIPをすべて展開したフォルダーでPowerShellを開きます。ゲームパスは環境に合わせて変更してください。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1 -GamePath "C:\Program Files (x86)\Steam\steamapps\common\Brigand"
```

本編既定はBRIGAND - OAXACAです。別言語や独自日本語版は、実在するAssets名を-AssetSetへ指定してください。DLC専用画像はこの版の対象外です。

削除は、同じ展開先・引数でUninstall.ps1を実行します。StateとBackupsを残してください。状態確認はStatus.ps1（同じゲームパス・AssetSet）です。

導入・復元: https://github.com/DosCoiDev/brigand-balaclava-mods/blob/main/docs/INSTALL_JA.md
対応範囲: https://github.com/DosCoiDev/brigand-balaclava-mods/blob/main/docs/COMPATIBILITY_JA.md
トラブル対処: https://github.com/DosCoiDev/brigand-balaclava-mods/blob/main/docs/TROUBLESHOOTING_JA.md

## 共通の注意

DEFAULTは原版のまま保ち、ストーリー側の画像で上書きします。StateとBackupsは導入時に作成されるため、展開先ごと保管してください。別の場所へ再展開しても導入記録は移りません。異なる外見MODや不明な原版はハッシュ照合で停止します。

ゲームモデル・EXE・BSL・装備性能・入手条件・日本語化データは変更しません。ゲーム内の全衣装・全編プレイは未確認です。プレビューはソフトウェア描画です。

公式ストア: https://store.steampowered.com/app/652410/Brigand_Oaxaca/
元画像の権利は原作者に帰属し、LICENSE_original.txtの条件に従います。コードはMITです。
