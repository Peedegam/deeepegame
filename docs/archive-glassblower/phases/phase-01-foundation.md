# Phase 01 — Foundation & Workshop Shell

- **Status:** pending
- **Depends on:** none
- **Can run in parallel with:** none (blocks everything)

## What
Create the Flutter + Flame project skeleton, bundle the font, define theme constants, set up routing between named screens (as placeholders), and wire local persistence. After this phase the app launches to a splash that lands on a placeholder Workshop, with no debug banner.

## Why
Every other phase needs a running app shell, shared theme constants, the bundled font, and a persistence layer to read/write shells, unlocks, current Tide, and settings.

## Scope (build only this)
1. Create project `tide_glassblower` (Flutter 3.44 / Dart 3.12). Confirm latest stable of pinned packages before locking versions.
2. Add dependencies in `pubspec.yaml`: `flame ^1.37.0`, `shared_preferences ^2.5.5`, `hive_ce ^2.19.3` (declare now; only used in Phase 06 if needed). Do **not** add audio/image/sprite packages or `flame_audio`.
3. Bundle the font: download `Spectral` weights 400/500/600/700 into `assets/fonts/`, declare under `fonts:` in `pubspec.yaml` (see `DESIGN_LANGUAGE.md` §2). No `google_fonts` runtime fetch.
4. `lib/main.dart`: `MaterialApp` with `debugShowCheckedModeBanner: false`, default `fontFamily: 'Spectral'`, dark `ThemeData` seeded from the palette. Lock orientation to portrait.
5. `lib/theme/tide_colors.dart` and `lib/theme/tide_text.dart`: encode the full palette and type scale from `DESIGN_LANGUAGE.md` as constants + a responsive text-scale helper.
6. `lib/app/routes.dart`: named routes for every screen in the GDD flow; create placeholder `Scaffold`s (gradient background) for each so navigation compiles.
7. `lib/data/save_store.dart`: a `SaveStore` wrapper over `shared_preferences` exposing typed getters/setters for: `shells` (int), `unlockedColors` (List<String>), `equippedTool` (String?), `currentTide` (int), `soundOn` (bool), `hapticsOn` (bool), `curioShelf` (JSON string list). Provide sane defaults (Seafoam Green unlocked, sound+haptics on, Tide 1).
8. Splash screen (`The Furnace Wakes`) that auto-advances to the Workshop route after ~1.5s (full visuals come in Phase 04/07; here just route correctly).

## Out of scope
- Real gameplay/mechanic (Phase 02), real screen layouts/visuals (Phase 04/07), scoring (Phase 03), economy (Phase 06).

## References
- docs/GDD.md — §6 (play/pause), §7 (screen list), §8 (flow)
- docs/DESIGN_LANGUAGE.md — §1 colors, §2 typography/bundling, §3 spacing
- docs/COMPLIANCE.md — keep all checks NO (offline persistence only, no network)

## Verify
`flutter run` launches with no debug banner, shows the splash, auto-routes to a Workshop placeholder. `flutter analyze` is clean. `SaveStore` round-trips a value across app restarts (set shells, relaunch, read back).

## On completion
- Set Status to done; note created file paths and locked package versions.
- Update the Phase 01 row in `docs/IMPLEMENTATION_PLAN.md`.
