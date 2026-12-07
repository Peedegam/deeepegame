# Tide Glassblower — Game Design Document

> A calm seaside craft game. You run a glassblowing stall at the tide's edge. Gather molten glass on the pipe, breathe and shape it to match each customer's commission before the heat sets, and earn shells to unlock new sea-glass colors and tools.

---

## 1. Core concept

**Tide Glassblower** is a one-screen, gesture-driven artisan game. A glowing **gather** of molten glass sits on the end of your **pipe**. A customer posts a **commission** — a ghosted silhouette of the shape they want (a bud vase, a buoy float, a gull, a tide-bell). You **breathe** air into the gather to inflate it, **draw** it taller, and **pinch** or **swell** it at any height to sculpt necks, bellies and feet. The glass is racing the **heat**: it glows white-hot, then cools through its sea-glass tint and **sets**. When it sets, your shape is graded against the commission. Closer match = higher grade = more **shells**.

It is meant to feel slow, warm and satisfying — the tension comes from cooling glass, never from threat.

### Design pillars
1. **The glass is alive** — it glows, sags, cools, and sets. Every piece feels molten and physical.
2. **Shape with your hands** — tap and swipe map directly to real glassblowing actions (breath, draw, pinch, swell).
3. **Calm craft, honest pay** — no threat, no timers screaming; just heat that quietly runs out and shells that reward care.

---

## 2. How the game works (player view)

1. The customer's **commission** appears at the top as a soft ghost silhouette (the target profile).
2. Your **gather** starts as a small glowing blob on the pipe, centered on screen.
3. You shape it with gestures while it is hot:
   - **Breathe** — *tap* the gather: puffs air in, rounding and growing it evenly.
   - **Draw** — *swipe up/down* on the gather: stretches it taller or settles it shorter.
   - **Pinch** — *swipe inward* (toward the pipe axis) at a height: narrows that band into a neck or waist.
   - **Swell** — *drag outward* at a height: bulges that band into a belly or foot.
4. The gather's **heat** bar drains continuously. As it cools, the glow fades from white-hot → its sea-glass color, and the glass gets **stiffer** (your gestures move it less). When heat reaches the **set line**, the piece locks.
5. The locked profile is compared to the commission. You get a **mark** (grade) and earn **shells**.
6. Hit the day's quota of marks to clear the **Tide** (level) and move to the next, richer market.

There is no combat, no enemy, no failure state more dramatic than a piece that **cracks** because it set too far off the shape.

---

## 3. Core mechanic detail

### 3.1 The gather as a profile
The gather is modeled as a **profile of revolution**: an array of radius samples along the vertical pipe axis (e.g. 24 bands from foot to lip). Each band has a radius. Rendering mirrors the radii left/right around the axis to draw a symmetrical glass form via `CustomPainter`. This is the simplest model that yields vases, floats, bells and bulbs without any mesh or physics engine.

### 3.2 Gestures → profile edits
| Gesture | Glassblowing action | Effect on profile |
|---|---|---|
| Tap anywhere on gather | **Breathe** | Adds a fixed "air" amount: every band radius increases, weighted toward the middle (rounds it out). |
| Swipe up | **Draw out** | Stretches the profile taller (vertical scale up), thinning radii slightly (volume conserved feel). |
| Swipe down | **Settle** | Compresses the profile shorter, radii thicken slightly. |
| Swipe inward at height *h* | **Pinch** | Reduces radii in a band around *h* (Gaussian falloff) → forms a neck/waist. |
| Drag outward at height *h* | **Swell** | Increases radii in a band around *h* → forms a belly/foot. |

All edits are scaled by a **malleability** factor = current heat. Hot glass (high heat) moves a lot per gesture; cooling glass barely moves; set glass does not move at all.

### 3.3 Heat & setting
- **Heat** starts at 100% (white-hot) and drains at a per-commission rate.
- Visual: glow intensity and color temperature track heat. White-hot → the chosen sea-glass tint → matte when set.
- At heat = 0 the piece **sets**: gestures stop working, the piece is graded.
- A **Reheat** action (limited per Tide) returns heat partway, letting the player keep shaping a piece they aren't happy with.

### 3.4 Matching & marks
On set, compute match = `1 - clamp(meanNormalizedRadiusError, 0, 1)` between gather profile and commission profile (both normalized to the same height/scale before comparison, so the player is graded on *form*, not absolute size). If the commission requests a specific color, a wrong sand color applies a small match penalty.

| Match | Mark (grade) | Result |
|---|---|---|
| 95–100% | **Master's Mark** | Top shells + piece added to the Curio Shelf |
| 80–94% | **Fine Work** | High shells |
| 60–79% | **Sea-Worthy** | Pass, standard shells |
| 40–59% | **Rough Cast** | Weak shells, counts as a **misfire** |
| < 40% | **Cracked** | No shells, costs a **Reheat**/misfire |

---

## 4. Levels & progression — "Tides"

Progress is organized into **Tides** (levels). Each Tide is one market session with an ordered list of **commissions**.

- **Tide 1 — Low Tide Market:** 3 commissions, simple forms (rounded float, plain cup). Generous heat, wide tolerance.
- **Tide 2 — Morning Catch:** 4 commissions, introduces necks (bud vase, tide-bell).
- **Tide 3 — Harbor Fair:** 5 commissions, introduces feet + bellies (gull float, two-band vase).
- **Tide 4+ — Spring Tides:** 5–6 commissions, multi-inflection forms, faster cooling, tighter tolerance, occasional **color-specified** commissions.

### Clearing a Tide (win condition per level)
- Fulfill every commission in the Tide at **Sea-Worthy or better**, AND
- Reach the Tide's **shell quota** (shown on the order board).

### Failing a Tide (lose condition)
- Each Tide grants a small number of **Reheats** (e.g. 3) shared across its commissions. A **Cracked** piece consumes one. When Reheats hit 0 and a piece would crack, **The Furnace Cools** — the Tide ends unfinished and the player may relight and retry the Tide.

### Difficulty scaling (what actually changes per Tide)
1. **Commission complexity** — number of profile inflection points (smooth blob → neck → neck + foot → neck + belly + foot).
2. **Cooling rate** — heat drains faster, shortening the working window.
3. **Tolerance** — the match thresholds tighten (a "Fine Work" later requires a closer profile).
4. **Color requirement** — later commissions may demand a specific unlocked sand color.
5. **Quota** — shells needed to clear the Tide rise gradually.

No other systems scale. This keeps difficulty honest and readable.

---

## 5. Scoring & economy

- **Shells** are earned per commission = `baseShells × markMultiplier × tideMultiplier`.
- **Master's Mark** pieces are saved to the **Curio Shelf** (a persistent gallery of the player's best work — stores the profile + color, re-drawn from code, no images).
- Shells are spent only on **sand colors** (new sea-glass tints) and **tools** (e.g. *Steady Tongs*: gentler malleability falloff; *Long Reheat*: more heat per Reheat). All cosmetic/assistive, never randomized, never purchasable with money.

There is **no money, no IAP, no ads, no loot boxes, no randomized paid rewards** anywhere.

---

## 6. Play / pause / resume

- **Play:** From the Workshop (main menu), the player taps the glowing furnace mouth — **"Light the Furnace"** — to begin the current Tide.
- **Pause:** During shaping, a small banked-coals glyph (top corner) → **"Bank the Coals."** Pausing **freezes the heat drain** and the gather, and dims the scene to embers. This is fair: cooling does not continue while paused.
- **Resume:** **"Fan the Coals"** un-dims and resumes heat drain and shaping exactly where it left off.
- **Quit to Workshop:** From the pause overlay — **"Bank the Furnace"** — returns to the Workshop; progress within the current Tide is discarded (the Tide restarts next time), but unlocked colors, shells, and the Curio Shelf persist.

---

## 7. Screens

> Layouts are designed around the workshop scene and the player's emotional state, not centered button stacks. The world *is* the menu.

### 7.1 Splash — "The Furnace Wakes"
- Dark teal tide-night fills the screen. A single furnace ember in the lower third grows from a pinprick into a warm pulsing glow, casting light upward.
- The title **Tide Glassblower** is drawn as if molten — letters glow amber then cool to sea-glass green as the glow steadies.
- No buttons. Auto-advances to the Workshop after the glow settles (~1.5s). Tapping skips.

### 7.2 Main menu — "The Workshop" (environmental navigation)
A side-on view of a seaside glass stall at dusk. Navigation is embedded in objects, not a list:
- **Center-left: the furnace**, mouth glowing. Tapping it = **Light the Furnace** (start/continue the current Tide). A small chalk tag on its lip shows the current Tide name + quota.
- **Right: the Curio Shelf**, a wooden shelf holding miniature glowing renders of the player's Master's Mark pieces. Tapping it opens the **Curio Shelf** screen.
- **Foreground bench: the Apprentice's Ledger**, an open book. Tapping it opens **How to Blow Glass** (how-to-play).
- **Hanging by the furnace: a ring of tools / a lantern** — tapping opens **The Workbench** (settings).
- **Pinned to the post: a small notice** — tapping opens **The Honest Trade** (privacy).
- **Top-right: a shell tally** showing current shells, drawn as a small cord of shells.
- Ambient code-driven motion: furnace glow flickers, gentle parallax on a foam line at the bottom, a slow shell-cord sway. The eye is drawn to the warm furnace first (the primary action), then outward to the shelf and bench.

### 7.3 Gameplay — "At the Pipe"
- **Top third:** the **commission card** — a soft ghost silhouette of the target profile on a sand-colored card, with the commission name (e.g. *"A bud vase for the inn"*) and, if required, a colored sand dot.
- **Center:** the **gather** on the pipe, glowing, large and central — the clear focus. The pipe enters from the left edge; the gather hangs at its end.
- **Left edge HUD:** a vertical **heat gauge** styled as a glowing bar that drains downward, with a marked **set line** near the bottom.
- **Bottom-left:** **Reheats** remaining, drawn as small ember pips.
- **Top-left:** **Bank the Coals** (pause) glyph.
- **Bottom strip:** subtle hint of the current sand color and a live **match meter** (a faint shell that fills as the form approaches the commission) — quiet, not nagging.
- Feedback: each gesture gives a light `HapticFeedback` tick; setting gives a soft `SystemSound` + medium haptic.

### 7.4 Pause — "Banked Coals"
- The scene dims to embers; the gather and heat freeze.
- A centered warm panel with three theme-native choices: **Fan the Coals** (resume), **How to Blow Glass** (how-to-play), **Bank the Furnace** (quit to Workshop).
- Quiet, reassuring copy: *"The coals are banked. Your glass waits."*

### 7.5 Commission complete / piece set — "The Mark"
- The set piece slides to center on a small turning pedestal, re-drawn in its cooled color with a soft rim light.
- The **mark** stamps in over it (Master's Mark / Fine Work / Sea-Worthy / Rough Cast / Cracked) with a brief glow.
- Below: **shells earned** count up; if a Master's Mark, a line — *"Added to your Curio Shelf."*
- One forward action: **Next Order** (or **Finish the Tide** on the last commission).

### 7.6 Tide complete / progression — "The Tide Turns"
- Shown after the last commission of a Tide is cleared.
- A horizontal **tide line** across the screen marks Tides as cresting waves; the just-cleared Tide lights up, the next wave swells ahead.
- Summary: total shells this Tide, marks earned (row of stamps), pieces shelved.
- Actions: **Ride the Next Tide** (advance) and **Back to the Workshop**.

### 7.7 The Furnace Cools — "soft game-over"
- Triggered when Reheats run out on a cracked piece.
- The scene cools to deep teal, the furnace dims. Calm, non-punishing copy: *"The furnace has gone cold. Rest, then relight."*
- Actions: **Relight the Furnace** (retry this Tide) and **Back to the Workshop**.

### 7.8 Curio Shelf — collection screen
- A grid of wooden shelf slots, each holding a code-drawn miniature of a Master's Mark piece, glowing faintly in its color, with the commission name and Tide it came from.
- Empty slots read *"Awaiting your finest work."* Tapping a piece enlarges it on a turning pedestal.

### 7.9 How to Blow Glass — how-to-play
- Styled as the **Apprentice's Ledger** (handwritten ledger pages).
- Four illustrated-in-code steps: **Breathe** (tap), **Draw** (swipe up/down), **Pinch** (swipe in), **Swell** (drag out), each with a tiny live animated demo gather showing the gesture's effect.
- A short note on **Heat** and the **set line**, and on **Marks** and **Shells**.

### 7.10 The Workbench — settings
- Theme-native toggles drawn as workshop fixtures:
  - **Hearth Hum** (sound on/off — `SystemSound`).
  - **Glass Buzz** (haptics on/off — `HapticFeedback`).
  - **Tongs & Tools** (equip an unlocked tool).
  - **Choose your Sand** (select active sea-glass color from unlocked colors).
  - **The Honest Trade** (link to privacy).
  - **Wipe the Bench** (reset progress, with a calm confirm).

### 7.11 The Honest Trade — privacy policy (short)
- A single pinned-notice page, plain and honest:
  > **The Honest Trade.** Tide Glassblower is played entirely on your device. It collects no personal data, has no accounts, needs no internet, and shares nothing with anyone. Your shells, colors, and Curio Shelf are saved only on this device. That's the whole trade.

---

## 8. UI / UX flow

```mermaid
flowchart TD
    A[Splash: The Furnace Wakes] --> B[Workshop main menu]
    B -->|tap furnace: Light the Furnace| C[At the Pipe - shaping]
    B -->|tap shelf| H[Curio Shelf]
    B -->|tap ledger| I[How to Blow Glass]
    B -->|tap tools| J[The Workbench]
    B -->|tap notice| K[The Honest Trade]
    C -->|Bank the Coals| D[Banked Coals - pause]
    D -->|Fan the Coals| C
    D -->|Bank the Furnace| B
    C -->|piece sets| E[The Mark - result]
    E -->|Next Order| C
    E -->|last order cleared| F[The Tide Turns]
    E -->|Reheats exhausted + cracked| G[The Furnace Cools]
    F -->|Ride the Next Tide| C
    F -->|Back to the Workshop| B
    G -->|Relight the Furnace| C
    G -->|Back to the Workshop| B
    J -->|Choose your Sand / Tongs| J
    J --> K
    H --> B
    I --> B
```

---

## 9. Copy sheet (every UI string → function)

| String | Where | Function |
|---|---|---|
| Tide Glassblower | Splash / title | Game title |
| The Furnace Wakes | Splash | Splash label |
| Light the Furnace | Workshop (furnace) | Start / continue current Tide |
| The Workshop | Main menu | Main menu / hub name |
| Curio Shelf | Workshop / collection | Open collection of best pieces |
| Awaiting your finest work. | Curio Shelf empty slot | Empty collection slot text |
| How to Blow Glass | Workshop (ledger) / pause | Open how-to-play |
| The Apprentice's Ledger | How-to-play | How-to-play screen name |
| Breathe | How-to-play / mechanic | Tap to puff air into the gather |
| Draw | How-to-play / mechanic | Swipe up/down to stretch/settle |
| Pinch | How-to-play / mechanic | Swipe inward to form a neck |
| Swell | How-to-play / mechanic | Drag outward to form a belly/foot |
| The Workbench | Workshop (tools) | Open settings |
| Hearth Hum | Workbench | Sound on/off toggle |
| Glass Buzz | Workbench | Haptics on/off toggle |
| Tongs & Tools | Workbench | Equip an unlocked tool |
| Choose your Sand | Workbench | Select active sea-glass color |
| Wipe the Bench | Workbench | Reset all progress (confirm) |
| The Honest Trade | Workshop (notice) / Workbench | Open privacy policy |
| At the Pipe | Gameplay | Gameplay screen name |
| the gather | Gameplay | The molten glass blob |
| the pipe | Gameplay | The blowpipe holding the gather |
| Heat | Gameplay HUD | Cooling gauge label |
| set line | Gameplay HUD | Heat threshold where glass locks |
| Reheats | Gameplay HUD | Remaining reheat charges (lives) |
| match meter | Gameplay HUD | Live closeness-to-commission indicator |
| Bank the Coals | Gameplay | Pause |
| Banked Coals | Pause | Pause screen name |
| The coals are banked. Your glass waits. | Pause | Reassuring pause copy |
| Fan the Coals | Pause | Resume |
| Bank the Furnace | Pause | Quit to Workshop |
| The Mark | Result | Commission-complete screen name |
| Master's Mark | Result | Grade: 95–100% match (shelved) |
| Fine Work | Result | Grade: 80–94% |
| Sea-Worthy | Result | Grade: 60–79% (pass) |
| Rough Cast | Result | Grade: 40–59% (misfire) |
| Cracked | Result | Grade: <40% (costs a Reheat) |
| Added to your Curio Shelf. | Result | Master's Mark confirmation |
| Next Order | Result | Advance to next commission |
| Finish the Tide | Result | Complete final commission of Tide |
| The Tide Turns | Tide complete | Level-complete screen name |
| Ride the Next Tide | Tide complete | Advance to next Tide |
| Back to the Workshop | Tide complete / game over | Return to hub |
| The Furnace Cools | Game over | Soft game-over screen name |
| The furnace has gone cold. Rest, then relight. | Game over | Calm game-over copy |
| Relight the Furnace | Game over | Retry current Tide |
| Low Tide Market | Tide 1 | Level name |
| Morning Catch | Tide 2 | Level name |
| Harbor Fair | Tide 3 | Level name |
| Spring Tides | Tide 4+ | Level name |
| shells | Throughout | Currency name |

---

## 10. What this game is NOT (scope guard)
- No combat, enemies, health, or threat.
- No money, ads, IAP, loot boxes, or randomized paid rewards.
- No accounts, network, leaderboards, chat, or location.
- No external art/audio/sprite/video files — everything is drawn in code; feedback is `HapticFeedback` + `SystemSound` only; one bundled Google Font + a generated launcher icon are the only binaries.
