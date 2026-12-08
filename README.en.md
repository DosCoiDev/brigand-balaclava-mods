# Brigand: Oaxaca — Two-hole balaclava mods

[日本語](README.md) · [Download the three mod ZIPs](https://github.com/DosCoiDev/brigand-balaclava-mods/releases/latest)

Image-only, unofficial mods covering the mouth with the original knitted fabric while retaining two eye openings.

| Package | Scope |
|---|---|
| Main 1.1.1 | Oaxaca protagonist: 13 DDS textures and 13 portraits. |
| DLC 1.2.1 | Keeps each DLC protagonist/outfit; covers 15 installed story/language profiles (392 image targets in the investigated installation). |
| Panama-to-Oaxaca 1.0.1 | Replaces Panama appearance with the Main mod; 13 DDS and 14 portraits. English and Chinese Panama only. |

Install Main and/or DLC first. Install Panama-to-Oaxaca last only if wanted; it does not change Battles/Fortress. Panama's extra shirtless portrait has no Main counterpart and maps to the unarmored work-clothes portrait. Gameplay, equipment statistics, unlock conditions, models, executables and BSL scripts stay unchanged.

Extract a Release ZIP, close the game/launcher, then run its PowerShell installer with `-GamePath` pointing to your game directory. Main uses `Install.ps1`; DLC uses `Install-DLC.ps1`; Panama uses `Install.ps1` (English) or `Install-All.ps1` (both installed Panama languages). Use the corresponding Uninstall script to restore the pre-install state. Remove the Panama overlay before removing the underlying DLC mod.

**Keep the extraction directory, including State and Backups.** Re-extracting to another directory does not transfer your existing installation records. Use the old folder, or the DLC recovery utility with the original installation folder. Hash checks are intentionally not bypassed.

**DEFAULT remains original.** Story-specific `Assets/<story>/Images` overrides supply the mod. Custom Japanese-translation stories can be targeted by their actual Assets folder name, without changing translations.

DDS: 512×512, BC1/DXT1, ten mip levels, original header and opaque alpha retained. Native PNG/BMP formats are retained. Low mip levels can share compression blocks across UV islands; edited blocks may show small compression changes.

Verified against Steam 18.9B / Build 27019873. The runtime head meshes were inspected read-only and have no physical mouth opening. Assets, restoration and conflict handling were checked. Preview images are software renders of the unchanged source model, not in-game captures. Full in-game outfit/playthrough testing is not complete.

Original game assets remain their authors' property, under the [official modding terms](docs/GAME_MODDING_LICENSE.txt). Utility code: MIT. No game executable is distributed. Official store: [Brigand: Oaxaca](https://store.steampowered.com/app/652410/Brigand_Oaxaca/).
