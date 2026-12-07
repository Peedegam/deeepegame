# Harbor Lights — Game Design Document

> Describes the game as built. The roadmap that produced it is in [IMPROVEMENT_PLAN.md](IMPROVEMENT_PLAN.md).

## 1. Concept
You are the new lamplighter of a storm-hit harbour town. Each puzzle is one tangled lamp board somewhere in town. Solve it and that part of the harbour lights up on the main map. Calm, untimed by default, fully offline.

## 2. Core rule
- A board is a grid; each slot is water/rock (not part of the puzzle) or a lamp.
- Tapping a lamp adds one step to every lamp in its **effect set**; the board is solved when every lamp is dark.
- Every board is built by tapping an all-dark board, so it is always solvable. An exact solver (Gaussian elimination over GF(2)/GF(3), with a null-space search for the minimum) computes **par**, the true fewest taps, and powers hints. Code: `lib/game/board.dart`, `lib/game/solver.dart`.

### Lamp types
| Type | Layout char | Effect |
|---|---|---|
| Lamp | `o` | self + 4 orthogonal neighbours |
| Rusted lamp | `#` | cannot be tapped; must still go dark |
| Diagonal lens | `x` | self + 4 diagonal neighbours |
| Row beam | `-` | whole row |
| Column beam | `\|` | whole column |
| Buoy pair | `a`–`e` | plus-shape **and** its roped partner |
| Three-colour (district modulus 3) | any | lamps cycle dark → amber → red → dark |

## 3. Campaign — five districts × 15 boards
| District | New idea | Opens at |
|---|---|---|
| The Pier | Shaped boards (holes) | start |
| Fish Market | Rusted lamps | Pier finale + 20★ |
| Old Town | Lenses | Market finale + 50★ |
| Shipyard | Buoys on ropes | Old Town finale + 85★ |
| The Lighthouse | Three-colour lamps | Shipyard finale + 120★ |

Boards 1–3 of each district are tutorials (fixed start, one-line tip, first tap glows on the guided ones). Board 15 is the **Keeper's Challenge**. Boards inside a district unlock in order. Data: `lib/game/district_data.dart`.

## 4. Scoring & economy
- **Stars:** ★★★ at or under par · ★★ within par + 2 · ★ any solve.
- **Shells** (earned only by playing): first clear `10 + 5×stars + 2×district`, star improvement `5 per extra star`, replay `2`. Daily first solve `25 + 5×stars`. Night Watch `3/board + 2/at-par board + 10 for a new best`. Achievements `+20`.
- **Lantern oil** (hints): start 5, max 10; +1 for a first-time ★★★ and per Daily Lamp. Never sold.
- **Lamp Shop:** glow colours, lamp styles, board themes, harbour decorations. Fixed prices, no randomness, no real money.
- **Undo / Restart:** free and unlimited.

## 5. Modes
- **Daily Lamp** (after Pier board 3): one generated board per calendar date, with a different flavour each weekday (Sunday = three-colour). Streak calendar. Works offline.
- **Night Watch** (after the Fish Market): endless and timed. Start with 90 s; each solve +15 s (+25 at par), capped at 180 s. Difficulty rises each board and mixes in every mechanic the player has met. Pauses automatically when the app is backgrounded.

## 6. Screens
Splash → **Harbour map** (scrollable code-drawn panorama; Continue, Daily, Night Watch, Shop, Log, How to Play, Settings) → District (15 tiles) → Puzzle → Result → next board / District complete celebration.
Also: Keeper's Log (stats + 21 achievements), Lamp Shop, Lamplighter's Guide (rules with playable demo boards), Settings (sound, vibration, privacy, credits, reset), Privacy, Credits.

## 7. Feel
- Ripple animation: lamps flip outward from the tapped tile, so each tap's effect is visible.
- Synthesised sound effects + calm sea ambience (`tool/make_sfx.py`), haptics, both toggleable.
- Accessibility: lit/dark shown by icon shape, three-colour lamps carry 1/2 dots, every lamp has a screen-reader label, 48 dp+ controls, responsive text.

## 8. Scope guard
No combat, online features, accounts, ads, purchases, location, chat or user-generated content.
