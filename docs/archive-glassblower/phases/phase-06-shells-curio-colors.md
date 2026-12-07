# Phase 06 — Shells, Curio Shelf & Sand Colors

- **Status:** pending
- **Depends on:** 03, 04
- **Can run in parallel with:** 05

## What
Implement the economy: earn and persist **shells**, save **Master's Mark** pieces to the **Curio Shelf**, and let the player **unlock sand colors** (and tools) and select the active color — all offline, no money.

## Why
Gives the player a reason to keep crafting and improving. Plugs into the crediting hook from Phase 05 and the Curio Shelf / Workbench screens from Phase 04.

## Scope (build only this)
1. `lib/data/economy.dart`: `creditShells(mark, tideMultiplier)` using the GDD formula (`baseShells × markMultiplier × tideMultiplier`); read/write `shells` via `SaveStore`; expose a `ChangeNotifier` so the shell tally updates everywhere.
2. **Curio Shelf persistence:** on a Master's Mark, save `{commissionName, tideName, radii, colorId}` as JSON into `SaveStore.curioShelf`. Curio Shelf screen (Phase 04) reads this and re-draws miniatures from the stored `radii` + color (no images). If the list grows large, migrate this single list to `hive_ce`; otherwise keep JSON in `shared_preferences`.
3. **Sand color store:** `lib/data/colors_store.dart` listing the sea-glass tints from `DESIGN_LANGUAGE.md` §1 with shell prices (Seafoam Green free/default). `unlock(colorId)` deducts shells and adds to `unlockedColors`; `selectActiveColor(colorId)` persists the active color used by the gather render and color-required commissions.
4. **Tools (optional, simple):** a tiny set of assistive tools (e.g. *Steady Tongs* gentler falloff, *Long Reheat* more heat per reheat) bought with shells and equipped via `equippedTool`; apply their effect in the gather/heat constants. Keep to 2–3 tools max.
5. Wire **Choose your Sand** and **Tongs & Tools** in The Workbench to this store; show prices, lock state, and current selection. Confirm purchases with calm copy. No randomization, no currency packs.

## Out of scope
- Tide sequencing/win-loss (Phase 05 — consume its crediting hook). Screen layouts (Phase 04 — fill in their data here). Visual polish (Phase 07).

## References
- docs/GDD.md — §5 (economy, Curio Shelf), §7.8 (Curio Shelf), §7.10 (Workbench)
- docs/DESIGN_LANGUAGE.md — §1 (sea-glass tints), §5 (toggles, cards)
- docs/COMPLIANCE.md — keep all checks NO (no real money, no IAP, no loot boxes, no randomized rewards)

## Verify
Earn shells from a Master's Mark and see the tally rise and persist across restart. The piece appears on the Curio Shelf, re-drawn from stored data. Unlock a new sand color (shells deducted, persists), select it, and confirm the gather and a color-required commission use it. Buying with insufficient shells is blocked with calm copy.

## On completion
- Set Status to done; note economy constants, color prices, tool effects, and storage choice (JSON vs hive_ce).
- Update the Phase 06 row in `docs/IMPLEMENTATION_PLAN.md`.
