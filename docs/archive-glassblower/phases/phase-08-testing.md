# Phase 08 — Testing & Bug Fixing

- **Status:** pending
- **Depends on:** 02, 03, 04, 05, 06, 07
- **Can run in parallel with:** none

## What
Verify the whole game works end-to-end and fix bugs: the mechanic, scoring, progression, economy, persistence, navigation, and the theme pass. Add lightweight automated tests where they add value, and run a full manual playthrough.

## Why
Catches integration issues between phases before release prep. Ensures the game is stable, fair, and matches the GDD.

## Scope (build only this)
1. **Unit tests:** `matcher` (identical/different/known-band, color penalty), `mark` thresholds, `economy.creditShells` math, `GatherProfile` edits (breathe/draw/pinch/swell bounds & clamping), `Heat` drain/reheat/set.
2. **Widget/flow tests:** navigation reaches every screen per the GDD flowchart; pause freezes heat; settings + shells + unlocks + Curio Shelf persist across restart (mock `SaveStore`).
3. **Manual playthrough checklist:** play Tides 1→3, confirm difficulty scales (complexity, cooling, tolerance, quota), Reheats deplete → The Furnace Cools → Relight, Master's Mark shelves a piece, unlocking/selecting a color works and affects color-required commissions.
4. **Responsiveness pass:** 360-wide small phone and a large phone — text readable, hit targets ≥48px, gather never overlapped by HUD.
5. **Performance:** check frame rate during shaping with particles on; fix any jank.
6. Fix all `flutter analyze` issues; remove the Phase 02 debug harness route.
7. Log fixed bugs briefly in this file.

## Out of scope
- New features or scope additions. Store/icon/build config (Phase 09).

## References
- docs/GDD.md — all sections (source of truth for expected behavior)
- docs/DESIGN_LANGUAGE.md — §6 responsiveness
- docs/COMPLIANCE.md — re-verify all 14 checks stay NO

## Verify
`flutter test` passes; `flutter analyze` clean; the manual checklist is fully green on two device sizes; no debug-only routes remain.

## On completion
- Set Status to done; list tests added and notable bugs fixed.
- Update the Phase 08 row in `docs/IMPLEMENTATION_PLAN.md`.
