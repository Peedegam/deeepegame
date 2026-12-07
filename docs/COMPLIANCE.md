# Harbor Lights — Compliance

Every design, asset and mechanic decision must keep all 14 checks at **NO**. Re-run the full audit (`game-compliance` skill) before each release.

| # | Check | Answer | Why it stays NO |
|---|---|---|---|
| 1 | Violence, blood, or gore | **NO** | The only action is tapping lamps to switch them off. |
| 2 | Scary / horrifying content | **NO** | Calm harbour at night; when the optional Night Watch timer ends the screen simply says "Dawn breaks". |
| 3 | Sexual content / nudity | **NO** | No characters' bodies; the content is lamps and a harbour. |
| 4 | Gambling (real/simulated/themed) | **NO** | No loot boxes, slots or random rewards. Shells come only from solving boards and achievements; every shop item has a fixed price. Random numbers are only used to build puzzle boards. |
| 5 | Offensive language | **NO** | All copy is gentle harbour language. |
| 6 | Drugs, alcohol, tobacco | **NO** | None referenced. |
| 7 | Crude humour | **NO** | None. |
| 8 | Digital purchases / cash-convertible rewards / NFTs | **NO** | Fully offline; no IAP, no ads. Shells exist only on the device. |
| 9 | User communication | **NO** | Single-player; no chat, sharing or multiplayer. |
| 10 | Sharing precise location | **NO** | No location APIs or permissions. |
| 11 | Nazi symbols or propaganda | **NO** | None. |
| 12 | Distortion of Korean historical facts | **NO** | No historical or political content. |
| 13 | Advocacy of terrorism | **NO** | None. |
| 14 | Realistic crime / criminal techniques | **NO** | None. |

## Structural guarantees
- **Offline:** no network packages, no INTERNET permission, no accounts, no analytics.
- **No data collection:** stars, shells, oil, shop items, achievements, daily history and settings are stored on the device with `shared_preferences`.
- **No third-party media:** visuals are drawn in code. Bundled files: the `Spectral` font (SIL Open Font Licence, credited in-app), sound effects synthesised by `tool/make_sfx.py`, and the launcher icon drawn by `tool/make_store_art.py`.
- **Packages:** `shared_preferences` and `audioplayers`; neither adds a permission. Merged manifest should request no permissions — confirm on the first release build.
- **No trademarks:** never use the name "Lights Out" (a Tiger Electronics / Hasbro trademark) in the app, store listing or keywords. Describe it as "a lamp-toggling logic puzzle".
