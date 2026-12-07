# Phase 04 — Screens & Navigation Flow

- **Status:** pending
- **Depends on:** 01
- **Can run in parallel with:** 02

## What
Build every screen from the GDD with its themed layout and wire the full navigation flow: Splash → Workshop → At the Pipe → (pause / result / Tide turns / game over), plus Curio Shelf, How to Blow Glass, The Workbench, The Honest Trade.

## Why
Gives the game its full shape and connective tissue. The gameplay screen hosts the Phase 02 gather and Phase 03 commission; Tides (05) and economy (06) plug into these screens.

## Scope (build only this)
1. **Splash — The Furnace Wakes** (`lib/screens/splash_screen.dart`): growing ember glow, molten title; auto-advance + tap-to-skip.
2. **Workshop main menu** (`lib/screens/workshop_screen.dart`): environmental scene with tappable furnace (Light the Furnace), Curio Shelf, Apprentice's Ledger, tool ring (The Workbench), pinned notice (The Honest Trade), and a shell tally. Large hit zones. Use a `Stack` with positioned, code-drawn objects.
3. **At the Pipe** (`lib/screens/pipe_screen.dart`): commission card (top, uses `ghost_painter`), the gather (center, hosts Phase 02 controller), heat gauge (left), Reheat pips (bottom-left placeholder), match meter (bottom), Bank the Coals (top-left). Wire pause.
4. **Banked Coals (pause)** overlay: freeze heat + gather, dim scene; Fan the Coals / How to Blow Glass / Bank the Furnace.
5. **The Mark (result)** (`lib/screens/mark_screen.dart`): set piece on pedestal, mark stamp, shells count-up placeholder, Next Order / Finish the Tide.
6. **The Tide Turns** (`lib/screens/tide_turns_screen.dart`): tide-line summary; Ride the Next Tide / Back to the Workshop.
7. **The Furnace Cools (game over)** (`lib/screens/furnace_cools_screen.dart`): calm copy; Relight the Furnace / Back to the Workshop.
8. **Curio Shelf** (`lib/screens/curio_shelf_screen.dart`): grid of shelf slots with code-drawn miniatures (reads from `SaveStore`; empty states).
9. **How to Blow Glass** (`lib/screens/ledger_screen.dart`): ledger pages with four mini live gesture demos reusing the gather.
10. **The Workbench** (`lib/screens/workbench_screen.dart`): Hearth Hum, Glass Buzz toggles (persist via `SaveStore`), Tongs & Tools, Choose your Sand, link to The Honest Trade, Wipe the Bench (confirm).
11. **The Honest Trade** (`lib/screens/honest_trade_screen.dart`): the short privacy text from the GDD.
12. Wire all routes per the GDD flowchart; use warm crossfade transitions (basic here; polished in 07).

## Out of scope
- Final particle/glow polish & transitions tuning (Phase 07 — basic structure ok). Tide list/quota/Reheat logic & win-loss decisions (Phase 05). Shell crediting math, unlock purchases, Curio Shelf writing (Phase 06 — read/display placeholders here).

## References
- docs/GDD.md — §7 (every screen layout), §8 (flow), §9 (copy sheet — use exact strings)
- docs/DESIGN_LANGUAGE.md — §4 layout, §5 UI elements, §6 responsiveness
- docs/COMPLIANCE.md — keep all checks NO (privacy copy must stay accurate)

## Verify
Navigate the entire flow on-device: every GDD screen reachable, every button routes per the flowchart, pause freezes the gather, settings toggles persist across restart, all labels match the copy sheet exactly. Layouts hold on a 360-wide phone.

## On completion
- Set Status to done; note screen file paths and any shared widgets created.
- Update the Phase 04 row in `docs/IMPLEMENTATION_PLAN.md`.
