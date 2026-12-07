# Harbor Lights — Improvement Plan (Play Store–ready)

> Goal: turn the current prototype into a small but *clearly crafted* puzzle game that a Google Play reviewer (human or automated) would see as original, polished and worth keeping — not a template or "minimal functionality" app. Not a big game. A focused one, done well.

---

## 1. Where the game stands today (honest audit)

**What the code actually is:** a lamp-toggling grid puzzle called **Harbor Lights**. Tap a lamp → it and its 4 neighbours flip. Clear the grid before a countdown ends. Levels ("Harbors") grow from 3×3 to 6×6; there is a par move count, a solver-powered hint, a "Hot Streak" shell multiplier, and shells that buy lamp tints.

**What's good and worth keeping**
- Solid core: boards are guaranteed solvable, a real solver computes true par and hints (`lib/game/lights_solver.dart`), and there are unit tests.
- Offline, no ads, no IAP, no data collection — the cleanest possible compliance story.
- A coherent seaside/harbour mood with a bundled font and code-drawn visuals.

**What would get it flagged or ignored**

| Problem | Why it matters |
|---|---|
| **Identity crisis.** App label + package = `Tide Glassblower`; splash says `Harbor Lights`; docs (GDD, phases, COMPLIANCE) describe a *glassblowing* game that doesn't exist. Leftover code: Reheats, "Steady Tongs"/"Long Reheat" tools, Curio Shelf, "Cracked"/"Rough Cast" marks — none used by the screens. | Reviewers check that the listing, icon and app match. A mismatch looks auto-generated. |
| **It's a bare "Lights Out" clone.** The 5-cell toggle on a square grid is one of the most cloned puzzles on Play. | Play's *Spam & Minimum Functionality* policy targets near-identical, low-effort apps. The mechanic itself is fine (game rules aren't copyrightable), but it needs to be *yours*. |
| **"Lights Out" is a trademark** (Tiger Electronics / Hasbro). Code comments use it. | Never use "Lights Out" in the app name, store listing, or in-game text. Comments are harmless but clean them up anyway. |
| **Content is procedural only and repetitive.** Every level is "same grid, bigger, faster". | No reason to come back; nothing to discover. |
| **A countdown on a logic puzzle.** | Thinking puzzles + timers = frustration and quitting. Timer should be optional. |
| **Shells have almost nothing to buy** (only lamp tints). | A currency with nothing to spend on feels hollow. |
| **Signing keystore lives in `scripts/`** (`tidestudio-upload.jks` + base64). It's in `.gitignore`, but it's still inside the project folder. | If this folder is ever zipped/shared, your upload key leaks. Move it somewhere safe outside the project and back it up. |

**Decision:** keep the lamp-toggle engine (it's the strongest, tested part), drop the glassblowing leftovers entirely, and build a distinct game *around* that engine. Final name: **Harbor Lights** (do a quick Play Store search before publishing to make sure no big title already uses it; fall back to e.g. *Lamplighter's Harbor* if it does).

---

## 2. The improved game in one paragraph

You are the new **lamplighter of a forgotten harbour town**. Storms have scrambled the town's lamps and the fishing boats can't find their way home. Each puzzle is one lamp-board somewhere in town — the pier, the market, the lighthouse. Solve it and that part of the harbour *visibly comes back to life* on the main map: windows glow, a boat docks, gulls return. Across five districts you meet new kinds of lamps that change how the puzzle works, so the game keeps teaching you something new. A **Daily Lamp** and an endless **Night Watch** mode give you a reason to come back every day.

What makes it not-a-clone: **(1)** new lamp types that change the rules, **(2)** non-square, hand-designed boards, **(3)** a harbour that rebuilds as you play, **(4)** a calm, untimed default with par/stars instead of a stopwatch.

---

## 3. How it plays

### 3.1 Core rule (unchanged, but explained better)
Tap a lamp → it flips along with its neighbours. Goal: all lamps dark ("the harbour is calm"). Each board shows **par** = fewest taps possible (from the solver).

### 3.2 Scoring — stars, not a stopwatch
- ★★★ solve in par · ★★ par + 2 · ★ any solve.
- **Undo** is unlimited (removes frustration; stars still reflect total taps).
- **Restart** free. **Hints** cost one *Lantern Oil* (earned, never bought — see §5).
- The countdown becomes an optional **Storm** modifier (bonus shells), not the default.

### 3.3 New lamp types — the heart of the upgrade
Each district introduces **one** new idea, taught by 2–3 gentle tutorial boards before mixing it in. All of them reuse the existing board/solver model: each tile just has a different "press pattern" or is excluded from presses, so the GF(2) solver keeps working with small changes.

| District | New element | What it does |
|---|---|---|
| 1. The Pier | **Plain lamps** on shaped boards | Boards aren't square anymore: L-shapes, piers, holes (rocks/water). Teaches the basics. |
| 2. Fish Market | **Rusted lamps** | Can't be tapped — only flipped by neighbours. Forces planning. |
| 3. Old Town | **Lenses** | Diagonal lens flips the ✕ corners instead of the ✚ cross; beam lens flips its whole row. |
| 4. Shipyard | **Buoys on ropes** | Two linked lamps: flipping one always flips its partner, wherever it is. |
| 5. The Lighthouse | **Three-colour lamps** | Lamps cycle dark → amber → red → dark (mod 3). Final, hardest district; solver switches to mod-3 maths. |

### 3.4 Content volume (enough to feel complete, not bloated)
- **5 districts × 15 hand-picked boards = 75 campaign boards.** "Hand-picked" = the existing generator produces candidates, a small dev script filters for nice par/shape/difficulty, and you choose and save them as JSON in `assets/levels/`. Hand-curation is what reviewers and players feel as "effort".
- Each district ends with a **Keeper's Challenge** board (larger, mixes all mechanics so far) that unlocks the next district.
- **Daily Lamp:** one generated board per day, seeded from the device date — same for everyone, no internet needed. Calendar shows your solved days and streak.
- **Night Watch (endless):** unlocked after District 2. Random boards using everything you've unlocked, rising difficulty, best-run record.

### 3.5 Session shape
A typical session is 3–8 minutes: open → Daily Lamp → a couple of campaign boards → see the harbour light up → close. That is exactly the loop that brings people back.

---

## 4. Screens (simplified and consistent)

1. **Splash** — keep the current lamp-glow intro; title becomes Harbor Lights everywhere.
2. **Harbour Map (main menu)** — a side-scrolling, code-drawn panorama of five districts. Lit districts glow; dark ones are silhouettes. Tap a district → its board list. Top bar: shells, lantern oil, daily button, settings.
3. **District board list** — 15 tiles with star counts; locked tiles show a small padlock.
4. **Puzzle screen** — board centre, par + taps on top, Undo / Restart / Hint at the bottom. Tutorial boards show a one-line tip and a pulsing finger on the first tap.
5. **Solved** — stars stamp in, shells count up, the relevant harbour building lights up in a small vignette. "Next" button.
6. **District complete** — the district animates from dark to lit on the map; new mechanic teaser.
7. **Daily Lamp / calendar**, **Night Watch**, **Lamplighter's Log** (stats + achievements), **Lamp Shop** (cosmetics), **Settings**, **How to Play**, **Privacy**.

Delete or rewrite: `tide_in_screen` (timeout game-over → only appears in Storm mode), glassblowing names in `mark.dart`, tools, Curio Shelf.

---

## 5. Progression & economy (no money anywhere)

- **Shells** — earned per solve (more for more stars, daily, achievements). Spent in the **Lamp Shop** on purely cosmetic things: lamp styles (lantern, candle, sea-glass, paper lantern), board themes (dusk, fog, aurora), harbour decorations (a boat, bunting, a cat on the pier). Fixed prices, no randomness.
- **Lantern Oil (hints)** — start with 5; +1 per 3-star solve, +1 per daily. Max 10. Never sold.
- **Achievements (local)** — ~20, e.g. "Solve 10 boards at par", "7-day daily streak", "Clear a board with no undo". Shown in the Log with progress bars.
- **Stars gate districts lightly** (e.g. need 30 ★ to open District 3) — rewards replaying for 3 stars without hard walls.

No ads, no IAP, no loot boxes, no accounts, no internet. This keeps the compliance answers all **NO** and makes the Data Safety form trivial ("no data collected").

---

## 6. Feel & polish (what makes it not look AI-generated)

- **Juice on every tap:** lamp flips with a short scale + glow animation; ripple to neighbours staggered by ~40 ms so the player *sees* the pattern.
- **Sound:** current rule is `SystemSound` only, which sounds cheap. Recommend adding 6–8 tiny sound effects you **synthesise yourself** (e.g. with a free tool like sfxr/jsfxr, or generate them in a script) — soft "clink", solve chime, star stamps, gentle sea ambience loop. Self-made = no licensing risk. Keep a mute toggle.
- **Haptics:** light tick per tap, medium on solve (already present — keep).
- **Accessibility:** lit vs dark shown by *shape* (filled flame vs empty ring), not just colour; colour-blind-safe palette for three-colour lamps; respect system text size; large tap targets (≥48 dp).
- **Juicy transitions:** board slides in from the sea, the map pans to the district you just lit.
- **Consistent writing voice:** short, warm lamplighter lines ("The fish market is glowing again."). Write these yourself — personal copy is the strongest signal against "generic AI game".

---

## 7. Google Play readiness checklist (as of Nov 2026)

Confirm each item in the Play Console when you submit — requirements change.

**Policy / content**
- [ ] Name, icon, screenshots and in-app title all say the same thing (Harbor Lights).
- [ ] No "Lights Out" or any other trademark in name, description or keywords. Describe it as "a lamp-toggling logic puzzle".
- [ ] Original art only (all code-drawn) + your own SFX; bundled Spectral font is under the OFL licence — add an in-app "Credits & licences" line.
- [ ] Re-run the 14-point compliance check (`game-compliance` skill) after the rework; update `docs/COMPLIANCE.md` to describe *this* game.
- [ ] IARC content-rating questionnaire → expect "Everyone / PEGI 3".
- [ ] Target audience: choose **13+** unless you want to opt into the Families programme (that adds extra requirements; fine later).
- [ ] Data Safety form: "No data collected or shared".
- [ ] Privacy policy at a **public URL** (a free GitHub Pages page with the existing "Honest Trade" text works) + linked inside the app.

**Technical**
- [x] `applicationId` → `com.deepeeventure.harborlights` (it can never change after the first upload). App label → Harbor Lights.
- [ ] Target the API level Play currently requires (API 35 was required through 2025; new apps from Aug 2026 need API 36 — check the Console). Recent Flutter stable handles this and the 16 KB page-size requirement.
- [ ] Manifest requests **no** permissions; app works in airplane mode.
- [ ] Release AAB built by the existing GitHub Actions workflow; keystore moved out of the project folder and backed up in two places.
- [ ] Adaptive launcher icon designed for the new name.

**Store listing (where reviewers judge "effort")**
- [ ] 6–8 real screenshots: map lit up, each lamp type, daily calendar, shop.
- [ ] Feature graphic 1024×500.
- [ ] Description written by you: what it is, the 5 districts, daily puzzle, "no ads, no internet, no data". No "#1 / best game" claims, no keyword lists.
- [ ] Short 15–30 s gameplay video (optional, helps a lot).

**Personal developer account note:** new personal accounts must run a **closed test with at least 12 testers for 14 continuous days** before production access. Line up friends/family early; their feedback also improves the game.

---

## 8. Build roadmap

Each phase ends with a playable build. Rough effort assumes working with Claude in focused sessions.

| # | Phase | What gets done | Size |
|---|---|---|---|
| 1 | **Clean-up & rename** | One name everywhere (label, package, splash, docs). Delete glassblowing leftovers (tools, reheat, curio, unused marks). Rewrite GDD + COMPLIANCE for this game. Move keystore out. | S |
| 2 | **Engine upgrade** | Board supports holes/shapes, per-tile press patterns, untappable tiles, linked tiles, mod-3 lamps. Solver generalised (GF(2) and mod-3 Gaussian elimination). Undo stack. Unit tests for every tile type. | M |
| 3 | **Level pipeline** | Level JSON format + loader. Dev script that generates candidates and scores them. Curate District 1–2 (30 boards) first. | M |
| 4 | **Core screens** | Harbour Map, district list, new puzzle HUD (undo/restart/hint), stars result screen, district-complete animation. Remove default timer. | M |
| 5 | **Districts 3–5** | Lenses, buoys, three-colour lamps, tutorials, remaining 45 boards. | M |
| 6 | **Retention** | Daily Lamp + calendar, Night Watch endless, achievements, Lamplighter's Log, Lamp Shop with cosmetics. | M |
| 7 | **Polish** | Animations, self-made SFX + ambience, accessibility pass, writing pass in your own voice, credits screen. | M |
| 8 | **Test** | Widget tests, play every board, balance stars/par, closed test with 12+ testers for 14 days, fix feedback. | M |
| 9 | **Release** | Icon, screenshots, feature graphic, privacy URL, Data Safety, rating, compliance audit, signed AAB, submit. | S |

Start with **Phase 1 + 2** — the clean-up removes the biggest review risk immediately, and the engine upgrade unlocks everything else.

---

## 9. Scope guard (what we will *not* build)
No online features, no leaderboards, no accounts, no ads, no purchases, no characters with dialogue trees, no 3D. Five districts, one clear idea each, done well.
