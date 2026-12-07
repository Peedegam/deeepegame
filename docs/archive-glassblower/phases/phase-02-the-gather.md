# Phase 02 — The Gather (core mechanic)

- **Status:** pending
- **Depends on:** 01
- **Can run in parallel with:** 04

## What
Build the core shaping mechanic: the molten **gather** modeled as a radius profile, edited by **Breathe / Draw / Pinch / Swell** gestures, cooling via a **heat** value, rendered as glowing glass on the pipe. Deliver this as a self-contained, testable widget/Flame component with no scoring yet.

## Why
This is the heart of the game. Commissions (03), Tides (05), and the gameplay screen (04) all build on a working, good-feeling gather.

## Scope (build only this)
1. `lib/game/gather_profile.dart`: `GatherProfile` holding `List<double> radii` of fixed length `N` (start `N = 24`), normalized 0..1, plus a `height` scalar. Methods:
   - `breathe()` — add air: increase all radii, weighted toward center (bell weighting), clamped to max.
   - `draw(double dy)` — scale `height` up/down with slight inverse radius adjustment (volume feel).
   - `pinch(double normHeight, double amount)` — reduce radii with Gaussian falloff around `normHeight`.
   - `swell(double normHeight, double amount)` — increase radii with Gaussian falloff around `normHeight`.
   - All edits multiplied by a passed-in `malleability` (0..1).
2. `lib/game/heat.dart`: `Heat` value 1.0→0.0 with `drain(dt, rate)`, `reheat(amount)`, `isSet` (≤ 0), and `malleability` = eased function of heat (e.g. `heat` clamped, near 0 below set line).
3. `lib/game/gather_controller.dart` (`ChangeNotifier` or Flame component): owns a `GatherProfile` + `Heat`; ticks heat each frame; maps raw gestures to profile edits using current malleability; exposes current profile + heat for rendering/UI.
4. `lib/game/gather_painter.dart`: `CustomPainter` that mirrors radii around a vertical axis to draw the glass form: vertical gradient `White-Hot`→sand tint by heat, Sea Foam rim highlight, soft outer glow (heat-scaled). Draw the pipe entering from the left.
5. Gesture mapping on the gather surface: `onTap` → breathe; vertical drag → draw; horizontal drag toward axis → pinch at the touch height; horizontal drag away from axis → swell at the touch height. Edits animate ~120ms.
6. A throwaway harness screen (behind a debug route) to play with the gather and confirm feel before integration.

## Out of scope
- Targets/commissions, matching, grades (Phase 03). Real HUD/commission card (Phase 04). Reheat charges/economy (05/06). Final polish particles (07) — basic glow is fine here.

## References
- docs/GDD.md — §3 (mechanic detail), §3.2 gesture table, §3.3 heat
- docs/DESIGN_LANGUAGE.md — §1 hot-glass colors, §7 motion (edit easing, shimmer)
- docs/COMPLIANCE.md — keep all checks NO

## Verify
On the harness: tapping visibly inflates the gather; swiping up/down lengthens/shortens; swiping in/out forms a neck/belly at the touch height; the gather cools (color + glow fade) and stops responding when set; a haptic tick fires per gesture. No jank on a mid-range device.

## On completion
- Set Status to done; note files, chosen `N`, and tuned constants (air amount, falloff sigma, cooling rate default).
- Update the Phase 02 row in `docs/IMPLEMENTATION_PLAN.md`.
