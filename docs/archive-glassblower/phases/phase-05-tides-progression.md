# Phase 05 — Tides, Progression & Difficulty

- **Status:** pending
- **Depends on:** 03, 04
- **Can run in parallel with:** 06

## What
Define the **Tides** (levels) as ordered commission lists with quotas and Reheats, drive the play session through them, and apply difficulty scaling. Implement the win condition (clear a Tide) and lose condition (The Furnace Cools).

## Why
This is the progression spine: it sequences commissions, decides pass/fail, advances Tides, and feeds the result/Tide-turns/game-over screens built in Phase 04.

## Scope (build only this)
1. `lib/game/tide.dart`: `Tide { String name; List<Commission> commissions; int shellQuota; int reheats; double coolingRate; MarkThresholds thresholds; }`. Author Tides 1–5+ per GDD §4 (`Low Tide Market`, `Morning Catch`, `Harbor Fair`, `Spring Tides`…), scaling: complexity, cooling rate, tightened thresholds, quotas, and color requirements on later commissions.
2. `lib/game/tide_session.dart` (`ChangeNotifier`): runs the current Tide — current commission index, shells earned this Tide, marks list, **Reheats remaining**. Handles:
   - feeding each commission to the Pipe screen,
   - on set: get mark (Phase 03), credit shells (hook for Phase 06), record mark,
   - **Cracked** consumes a Reheat; reaching 0 Reheats on a crack triggers **The Furnace Cools**,
   - advancing to next commission, and Tide-clear check (all ≥ Sea-Worthy AND shells ≥ quota).
3. Wire **Reheat** action into the Pipe screen (consume a charge, call `heat.reheat`), and render the Reheat pips for real.
4. Connect outcomes to Phase 04 screens: result → Next Order/Finish the Tide; final commission cleared → The Tide Turns; failure → The Furnace Cools; advance/retry buttons mutate `currentTide` and restart the session.
5. Persist `currentTide` and unlocked progress via `SaveStore`. Within-Tide progress is intentionally not persisted (Tide restarts on quit, per GDD §6).

## Out of scope
- Shell spending / color unlocks / Curio Shelf writes (Phase 06 — just call the crediting hook). Visual polish of transitions (Phase 07). Screen layouts themselves (Phase 04).

## References
- docs/GDD.md — §4 (Tides, win/lose, difficulty scaling), §5 (scoring), §6 (quit behavior)
- docs/DESIGN_LANGUAGE.md — §5 (heat gauge, Reheat pips, match meter)
- docs/COMPLIANCE.md — keep all checks NO (no randomized paid rewards; Reheats are free in-game charges)

## Verify
Play Tide 1 end-to-end: complete all commissions → The Tide Turns → advance to Tide 2 (visibly harder: more inflections / faster cooling / tighter marks). Force cracks until Reheats hit 0 → The Furnace Cools → Relight restarts the same Tide. `currentTide` survives a restart.

## On completion
- Set Status to done; note Tide definitions, quotas, Reheat counts, and scaling constants.
- Update the Phase 05 row in `docs/IMPLEMENTATION_PLAN.md`.
