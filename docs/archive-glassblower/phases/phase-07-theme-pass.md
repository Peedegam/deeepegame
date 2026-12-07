# Phase 07 — Theme Pass: Art, Motion & Feedback

- **Status:** pending
- **Depends on:** 04
- **Can run in parallel with:** 05, 06

## What
Apply the full design language across the game: gradients, furnace glow, glass shimmer, particles, screen transitions, mark stamps, and built-in feedback (`HapticFeedback` + `SystemSound`). Turn the structurally-complete screens into the warm seaside-stall experience.

## Why
Phases 01–06 deliver working structure and logic; this phase makes it *feel* like Tide Glassblower — calm, warm, handmade — without adding any external media.

## Scope (build only this)
1. **Backgrounds:** apply the `Tide Night → Deep Lagoon` gradient to all screens; add the parallax Sea Foam line and gentle motion on the Workshop.
2. **Furnace glow:** radial `White-Hot → Furnace Amber → transparent` glow with the continuous sine flicker; brighten the furnace mouth as the primary action cue.
3. **Glass rendering polish:** refine `gather_painter` — translucent sand-tint fill, Sea Foam rim, heat shimmer while hot, visible stiffening/cooling, and the White-Hot→tint set flash (~600ms).
4. **Particles (code-only):** subtle ember sparks near the furnace and a small heat-haze above the hot gather, drawn in code (no sprite/asset files). Keep light for performance.
5. **Transitions:** warm crossfades (~300ms) through a faint ember tint between screens; pause dim-to-embers and resume reverse.
6. **Marks & results:** animate the mark stamp (scale-in + glow pulse); Master's Mark gets the radial White-Hot bloom; shells count-up animation.
7. **Feedback wiring:** route all `HapticFeedback` (selection per gesture, light on press, medium on set/mark, heavy on Cracked) and `SystemSound` (click on confirm/forward + set) through the `soundOn`/`hapticsOn` settings (Hearth Hum / Glass Buzz).
8. **Typography pass:** ensure every text uses the `Spectral` family and the correct scale tokens; verify responsive scaling.

## Out of scope
- New gameplay/logic, new screens, or economy changes (those are 02–06). No external media of any kind — all effects in code.

## References
- docs/DESIGN_LANGUAGE.md — §1 colors, §2 type, §7 motion, §8 feedback, §9 asset policy
- docs/GDD.md — §7 (per-screen visual intent), §3.3 (heat visuals)
- docs/COMPLIANCE.md — keep all checks NO (no audio files, no extra permissions)

## Verify
Visually compare each screen to its `DESIGN_LANGUAGE.md`/GDD description on-device: gradients, glow, glass cooling, transitions, and mark animations all present. Haptics/sound respect the Workbench toggles. Frame rate stays smooth on a mid-range phone (particles not heavy). No asset files added beyond the bundled font.

## On completion
- Set Status to done; note effect implementations and any performance tuning.
- Update the Phase 07 row in `docs/IMPLEMENTATION_PLAN.md`.
