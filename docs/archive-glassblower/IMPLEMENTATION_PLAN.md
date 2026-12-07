# Tide Glassblower — Implementation Plan

How to build **Tide Glassblower** (Flutter + Flame, offline, code-only media) quickly and cleanly. Each phase below has a self-contained brief in `docs/phases/`. Build sub-agents update the status table and their own phase file on completion.

**Guiding rule:** always pick the simplest method that works. The gather is a 1-D radius-profile model rendered with `CustomPainter` — no physics engine, no meshes, no sprites. State is plain Dart objects held by a single Flame game / a few `ChangeNotifier`s; persistence is `shared_preferences` (small key/values: shells, unlocked colors, equipped tool, current Tide, settings) plus `hive_ce` only if the Curio Shelf list grows large (start with `shared_preferences` + JSON; upgrade only if needed).

---

## Phase list

| # | Name | Summary | Depends on |
|---|---|---|---|
| 01 | Foundation & Workshop Shell | Flutter+Flame project, theme constants, font, routing, persistence, `debugShowCheckedModeBanner:false` | none |
| 02 | The Gather (core mechanic) | Profile model + Breathe/Draw/Pinch/Swell gestures + heat/cooling + render | 01 |
| 03 | Commissions & Marks | Target profiles, normalization, match scoring, grade thresholds | 02 |
| 04 | Screens & Navigation Flow | All screens (splash, Workshop, gameplay HUD, pause, results, Tide turns, game over, Curio Shelf, ledger, Workbench, privacy) wired per the flow | 01 |
| 05 | Tides, Progression & Difficulty | Tide definitions, quotas, Reheats, win/lose, difficulty scaling | 03, 04 |
| 06 | Shells, Curio Shelf & Sand Colors | Economy, unlock store, Curio Shelf persistence, color selection | 03, 04 |
| 07 | Theme Pass: Art, Motion & Feedback | Apply design language: gradients, glow, particles, transitions, haptics, `SystemSound` | 04 |
| 08 | Testing & Bug Fixing | Manual + widget tests across screens, mechanic, scoring, persistence | 02,03,04,05,06,07 |
| 09 | Release Prep | Launcher icon, app id/name, build config, compliance verify | 08 |

---

## Dependency graph

```mermaid
flowchart TD
    P01[01 Foundation & Workshop Shell] --> P02[02 The Gather]
    P01 --> P04[04 Screens & Navigation]
    P02 --> P03[03 Commissions & Marks]
    P03 --> P05[05 Tides & Progression]
    P04 --> P05
    P03 --> P06[06 Shells, Curio Shelf & Colors]
    P04 --> P06
    P04 --> P07[07 Theme Pass]
    P02 --> P08[08 Testing]
    P03 --> P08
    P04 --> P08
    P05 --> P08
    P06 --> P08
    P07 --> P08
    P08 --> P09[09 Release Prep]
```

**Parallelizable:** 02 and 04 can run in parallel after 01. 05 and 06 can run in parallel after 03+04. 07 can run alongside 05/06 once 04 exists.

---

## Status table

| Phase | Status | Notes |
|---|---|---|
| 01 Foundation & Workshop Shell | pending | |
| 02 The Gather | pending | |
| 03 Commissions & Marks | pending | |
| 04 Screens & Navigation Flow | pending | |
| 05 Tides, Progression & Difficulty | pending | |
| 06 Shells, Curio Shelf & Sand Colors | pending | |
| 07 Theme Pass: Art, Motion & Feedback | pending | |
| 08 Testing & Bug Fixing | pending | |
| 09 Release Prep | pending | |

---

## Asset rule (every phase)
No custom/external media. All visuals in code (`CustomPainter`/Flame canvas, gradients, animations); icons via Material/Cupertino/emoji; sound/vibration via `SystemSound` + `HapticFeedback` only (no `flame_audio`). Typography is bundled `Spectral` `.ttf`s (offline). The only other permitted binary is the generated launcher icon. Keep all 14 `COMPLIANCE.md` checks NO.
