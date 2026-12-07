# Phase 03 — Commissions & Marks

- **Status:** pending
- **Depends on:** 02
- **Can run in parallel with:** none (02 must exist; blocks 05/06)

## What
Define **commissions** (target glass forms as radius profiles), normalize and compare the player's set gather against the target, and produce a **match %** mapped to a **mark** (grade) per the GDD.

## Why
This turns the shaping toy from Phase 02 into a game with goals and feedback. Tides (05) and shells (06) consume the match/mark output.

## Scope (build only this)
1. `lib/game/commission.dart`: `Commission { String name; List<double> targetRadii; bool requiresColor; String? requiredColor; double coolingRate; }`. Provide a small authored library of commissions ordered by complexity:
   - simple blob/float (smooth bell), plain cup (near-cylinder),
   - bud vase (neck), tide-bell (flared lip + neck),
   - gull float + two-band vase (belly + foot), etc.
   Author each as a hand-tuned `targetRadii` array of length `N` (match Phase 02's `N`).
2. `lib/game/matcher.dart`:
   - Normalize both profiles to the same height and peak radius before comparing (grade **form**, not size).
   - `match = 1 - clamp(mean(|gatherR[i] - targetR[i]|) / scale, 0, 1)`.
   - Apply a small fixed penalty if `requiresColor` and the active sand color ≠ `requiredColor`.
3. `lib/game/mark.dart`: enum/`Mark` with thresholds from the GDD (`Master's Mark` ≥0.95, `Fine Work` ≥0.80, `Sea-Worthy` ≥0.60, `Rough Cast` ≥0.40, else `Cracked`). Thresholds passed in (so Phase 05 can tighten them per Tide). Helper to map match→mark and mark→shell multiplier.
4. `lib/game/ghost_painter.dart`: a `CustomPainter` that draws the commission target as a soft ghost silhouette for the commission card.
5. A live **match meter** value exposed continuously (current gather vs current commission) for the HUD.

## Out of scope
- HUD/commission-card layout (Phase 04). Reheat consumption / win-loss flow (Phase 05). Shell crediting & Curio Shelf save (Phase 06). Color unlock UI (Phase 06).

## References
- docs/GDD.md — §3.4 matching & marks, §4 commission complexity, §9 copy (mark names)
- docs/DESIGN_LANGUAGE.md — §1 (ghost/sand colors), §5 match meter
- docs/COMPLIANCE.md — keep all checks NO

## Verify
Unit test `matcher`: identical profiles → ~1.0; very different → near 0; a known close shape lands in the expected mark band. Color penalty applies only when required. The match meter updates live as the harness gather changes.

## On completion
- Set Status to done; note the commission library entries and final threshold/penalty constants.
- Update the Phase 03 row in `docs/IMPLEMENTATION_PLAN.md`.
