# Brigand: Oaxaca — Two-Hole Balaclava Mods / バラクラバMOD 3種

[English](README.en.md) · [ダウンロード（Releases）](https://github.com/DosCoiDev/brigand-balaclava-mods/releases/latest) · [導入・削除](docs/INSTALL_JA.md) · [困ったとき](docs/TROUBLESHOOTING_JA.md)

## English overview

Unofficial cosmetic mods for **Brigand: Oaxaca** that replace the original three-hole balaclava with a two-hole design, covering the mouth while retaining both eye openings. Gameplay, equipment stats, unlock conditions, models, executables and BSL scripts remain unchanged.

- **Main:** two-hole balaclava for the Oaxaca protagonist.
- **DLC:** two-hole designs that preserve each DLC protagonist and outfit.
- **Panama-to-Oaxaca (optional):** gives the Panama protagonist the Oaxaca appearance; English and Chinese Panama only.

**[Download the mod ZIPs](https://github.com/DosCoiDev/brigand-balaclava-mods/releases/latest)** · **[English README and installation instructions](README.en.md)**

Built against Steam 18.9B (Build 27019873). Asset, restoration and conflict-handling checks have been performed; full in-game outfit and playthrough testing is not complete.

If you also use the [Japanese Translation Mod](https://github.com/DosCoiDev/brigand-oaxaca-japanese-mod), install the balaclava mods first, then the translation mod.

---

口をニット生地で覆い、目の2穴だけを残す、非公式の画像差し替えMODです。ゲームシステム、装備性能、衣装の入手条件、モデル、EXE、BSL、セーブ、日本語化データは変更しません。

## どれを使う？

| ダウンロード | 対象・見た目 | 内容 |
|---|---|---|
| [**本編版 / Main 1.1.1**](https://github.com/DosCoiDev/brigand-balaclava-mods/releases/download/v2026.12.08/Brigand_Black_Balaclava_2Hole-v1.1.1.zip) | Oaxaca本編の主人公を2ホール姿にする | 13 DDS + 13 BMP |
| [**DLC版 / DLC 1.2.1**](https://github.com/DosCoiDev/brigand-balaclava-mods/releases/download/v2026.12.08/Brigand_Black_Balaclava_2Hole_DLC-v1.2.1.zip) | 各DLC固有の主人公と衣装を保ち、2ホール姿にする | 言語版を含む15ストーリー。調査環境では392画像 |
| [**PANAMA本編主人公版 / Panama-to-Oaxaca 1.0.1**](https://github.com/DosCoiDev/brigand-balaclava-mods/releases/download/v2026.12.08/Brigand_Panama_Oaxaca_2Hole-v1.0.1.zip) | PANAMAの主人公・衣装・アイコンを本編2ホール版へ揃える | 13 DDS + 14 BMP。PANAMA英語・中国語版のみ |

通常は本編版とDLC版を必要に応じて導入します。PANAMAも本編主人公へ統一したい場合だけ、最後にPANAMA本編主人公版を重ねます。BATTLES・FORTRESSはDLC版の状態を保ちます。

**ダウンロードはReleasesの3つのMOD ZIPから選んでください。** GitHubの「Source code」ZIPは開発用です。ゲーム本体は含みません。

## プレビュー

![本編の衣装比較](docs/previews/main-outfits.png)

上段が元の3ホール版、下段が2ホール版です。元モデルと画像から作成したソフトウェア描画で、ゲームのスクリーンショットではありません。

[本編アイコン](docs/previews/main-icons.png) · [DLCアイコン](docs/previews/dlc-icons.png) · [PANAMA→本編アイコン](docs/previews/panama-oaxaca-icons.png) · [口周辺の拡大](docs/previews/mouth-detail.png)

## 導入前に知っておくこと

- **DEFAULTは変更しません。** `Assets/<ストーリー名>/Images`に画像を置き、ゲーム標準の継承機能を使います。DEFAULTの画像が原版のままでも正常です。
- 導入時にSHA-256を照合し、元画像を`Backups`、導入記録を`State`へ保存します。この2フォルダーを含む展開先を保管してください。
- 新しい場所へZIPを展開しても、過去の導入記録は自動で移りません。導入済み画像を原版バックアップとして扱うことはしません。[再展開時の対処](docs/TROUBLESHOOTING_JA.md#別のフォルダーへ再展開した場合)
- 日本語化とは独立したオプションです。独自の日本語ストーリー名には、その実際のAssets名を指定します。[互換性](docs/COMPATIBILITY_JA.md)

## 検証範囲

Steam版18.9B / Build 27019873の資産で作成。5つの実行用モデルを読み取り専用で調べ、口は開口メッシュや透明抜きではなく、連続した不透明面上の描き込みだと確認しています。

DDSは512×512・DXT1/BC1・10ミップ、元ヘッダー・アルファを保持。PNG/BMPは元形式とサイズを保持。衣装・目元・復元・競合停止を検証しました。DLC版は実ゲームへの配置とハッシュ照合も確認済みです。**ゲーム内の全衣装切替・全編プレイの確認は未実施です。** [検証の詳細](docs/TESTING_JA.md)

## 配布条件・クレジット

元素材の権利は原作者に帰属します。[同梱のゲーム公式Modding License](docs/GAME_MODDING_LICENSE.txt)に従い、公式ストアへのリンクを含め、ゲームEXEを配布しません。管理用コードはMIT、ゲーム由来の画像はゲーム公式Modding Licenseの条件によります。[ライセンス区分](LICENSE)

公式ストア：[Brigand: Oaxaca](https://store.steampowered.com/app/652410/Brigand_Oaxaca/)


## DosCoiDev ASCII Logo
```
                                      ###################
                                  ######                #####
                                ####       #########        ####
                              ###      ##################      ###
                            ###      ######################      ###
                           ##      #########################      ###
                          ##       ##########################       ##
                         ##       # ####    #######     ######       ##
                        ##        ####   ##    ##   #     ## #       ###
                        ##        # ##        ####       #####        ##
                        #####      ##########################      #####
                         #####     ##########################     #####
                       ###       ##   ####################   #        ##
                        ##     ####   ####################  #####     ##
                        ###  ######## ## ############## ## ########  ##
                         ## # #########  ##############  ## ######## ##
                          ## #########   #           ##  #############
                          # ##########  ################ ############
                          ########   ###    ##    ##    ###  ########
                          # ######  ####  # ##  # ## ## ##   ########
                           #######   ###    ##    ##    ##   ########
                                  ######    ##    ##    ######
                                  ###########################
                                   ######################## #
                                   ###########    ###########

            #########                  ########          #  ########
            ##     ### ######  ###### ###       #######  #  ##     ## ###### #    #
            ##     ##  ##   ## ###### ###       ##   ## ##  ##     ## ###### ##  ##
            #########  ##   ##  #####  #######  ##   ## ##  ## ###### #####   ####
             #######    #####  #####    #######  #####   #  #######    #####   ##

                                     ######## ###  ########

```
