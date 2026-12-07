# Tide Glassblower — Compliance

Every design, asset, and mechanic decision must keep all 14 checks below at **NO**. If any choice would flip one to YES, change the design. This keeps the game Play-Store-safe by construction. (A full pre-submission audit lives in the `game-compliance` skill.)

| # | Check | Answer | Why it stays NO in Tide Glassblower |
|---|---|---|---|
| 1 | Violence, blood, or gore | **NO** | The only actions are breathing and shaping glass; no combat, no injury, no death. A failed piece "cracks" (sets off-shape) — no harm depicted. |
| 2 | Scary / horrifying content | **NO** | Calm seaside dusk, warm furnace glow, soft glass. No jump scares, no disturbing imagery or sounds. Game-over is the furnace gently going cold. |
| 3 | Sexual content / suggestiveness / nudity | **NO** | No characters' bodies; subject matter is glass vessels and a market stall. |
| 4 | Gambling (real/simulated/themed) | **NO** | No loot boxes, no slots, no dice, no randomized rewards. Shells are earned deterministically by skill; colors/tools are fixed-price unlocks. |
| 5 | Offensive language | **NO** | All copy is gentle, theme-native craft language (see GDD copy sheet). |
| 6 | Drugs, alcohol, tobacco | **NO** | The furnace is a glassblowing furnace; no substances referenced. Commissions are vessels (vases, floats, bells), not drinkware tied to alcohol branding. |
| 7 | Crude humor (bodily functions) | **NO** | Tone is calm and earnest; no crude humor anywhere. |
| 8 | Digital purchases / cash-convertible rewards / NFTs | **NO** | Fully offline; no IAP, no ads, no real currency, no NFTs. Shells exist only on-device and buy only in-game colors/tools. |
| 9 | User communication | **NO** | No chat, no multiplayer, no sharing, no messaging. Single-player only. |
| 10 | Sharing precise physical location | **NO** | No GPS, no maps, no location APIs. "Tides" are flavor, not real geolocation. |
| 11 | Nazi symbols or propaganda | **NO** | None present; art is abstract glass forms and seaside scenery. |
| 12 | Distortion of Korean historical facts / anti-national acts | **NO** | No historical or political content of any kind. |
| 13 | Advocacy of terrorism | **NO** | None present. |
| 14 | Realistic crime / criminal techniques | **NO** | None present; glassblowing shaping is a benign craft, not a how-to for anything illegal. |

## Structural guarantees
- **Offline by construction:** no network packages, no INTERNET permission, no accounts, no analytics. This satisfies items 8–10 naturally.
- **No data collection:** all state (shells, unlocked colors, equipped tool, current Tide, settings, Curio Shelf) is stored device-locally via `shared_preferences` (and optionally `hive_ce`). Nothing leaves the device.
- **No external media:** all visuals/animations are code-drawn (`CustomPainter`/Flame canvas, gradients, particles); feedback is `HapticFeedback` + `SystemSound` only (no audio files, no `flame_audio`, no extra permissions). The only binaries are the bundled `Spectral` font `.ttf`s and one generated launcher icon.
- **No randomized rewards:** marks and shells are a deterministic function of how closely the player matches the commission — never chance-based.

## Re-verify at these gates
- After **Phase 06** (economy): confirm no randomization or money path crept in (item 4, 8).
- After **Phase 07** (theme pass): confirm no audio/image files were added and no permissions introduced (items 2, structural).
- During **Phase 09** (release prep): final walk of all 14 checks; confirm the Android manifest requests **no** permissions and the app runs in airplane mode.
