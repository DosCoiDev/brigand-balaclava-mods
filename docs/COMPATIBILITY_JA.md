# 対応範囲と組み合わせ

## 本編版

作業着（player/player2/player3）、Thug Disguise（B）、Security Armor（C）、Combat Armor（D）、Power Armor（E）。player2/3のC/D/E派生も含みます。Advanced Power ArmorはEの画像を共有します。計13 DDS・13顔アイコンです。

DEFAULTの原版は保持します。選択したストーリーの`Images/Textures`と`Images/Faces`へ配置します。

## DLC版

| ストーリー | 言語・形態 | 専用画像と継承 |
|---|---|---|
| PANAMA | 英語・CN | 9 DDS + 6 BMPを専用編集。継承分込み各27画像 |
| BATTLES | 英語・CN | player.pngとfacePlayer.bmp。継承分込み各26画像 |
| FORTRESS | 英語・CN | BATTLESと同じ専用画像。各26画像 |
| FORTRESS | RU | 専用Assetsなし、共通画像を継承。26画像 |
| NIGHTMARE | 英語・CN・ES | playerB.pngの口だけを変更。各26画像 |
| PANZY | 英語 | 共通画像を継承。26画像 |
| SQUIRREL | 英語・CN | 共通画像を継承。各26画像 |
| MOD TUTOR | 英語・RU | 共通画像を継承。各26画像 |

調査環境ではDLC15プロファイル・計392画像です。実在するストーリーだけに導入します。未提供の将来のDLC・異なる原版への対応を保証するものではありません。

Playerを含む全ファイルを調べましたが、UI用playerCursor/playerNone、終了画面endPlayer、モデル・BSLは置換しません。DLC専用の実ファイルは41枚（18 DDS、7 PNG、16 BMP）で、同一の言語版画像はパッケージ内で共用しています。

## PANAMA本編主人公版

PANAMAの13 DDSを、本編2ホール版の同名DDSへ丸ごと対応付けます。手・首・衣装も本編版へ揃えます。13の同名アイコンに加え、facePlayerFを本編facePlayer2へ近似対応して計14アイコンになります。

本編に裸身アイコンがないため、Fは装甲のない作業着です。PANAMAの脱衣イベントの文面・処理は維持され、その場面でも作業着アイコンになります。対応は確認済みの固定表で、未確認装備を自動推測する機能ではありません。

英語・CNのPANAMA以外には書き込みません。BATTLES・FORTRESSはその時点の外見を維持します。PANAMAの身長・体格設定や武器モデルは変えません。

## 日本語化・他MOD

日本語化とは独立しています。翻訳ファイルやBSLを置き換えません。独自ストーリー名の日本語化には、実際のAssets名を本編版の`-AssetSet`へ指定してください。DLC日本語化が別の独自Assets名を使う場合、自動の言語判定は行いません。専用画像を含む場合は個別対応が必要です。

別の外見MODや不明な原版を検出すると停止します。同じ名前のPNG/DDSが混在する場合も、優先順位を推測して上書きしません。
