# Harbor Lights — Design Language

> Note: this palette and type system were first written for an earlier glassblowing concept. The colours and fonts carry over to Harbor Lights; ignore references to the gather/furnace mechanic.

The visual system for the game. Everything is drawn in code (Flutter `CustomPainter` / Flame canvas, gradients, animations) or uses Material icons / emoji. The only bundled binaries are one Google Font and a generated launcher icon. Keep all naming and styling in sync with `GDD.md`.

**Vibe:** a warm seaside glass stall at dusk. Cool tide-night surrounds a hot, glowing furnace. Glass is molten amber that cools into soft sea-glass tints. The feeling is *calm, warm, tactile, handmade* — the player should feel they are quietly making something beautiful, not racing a clock.

---

## 1. Color palette

All colors are code constants (no theme files needed beyond a Dart `class TideColors`).

### Surrounding world (cool tide-night)
| Role | Name | Hex | Use |
|---|---|---|---|
| Background base | Tide Night | `#0E2A33` | Deepest background, top of screens |
| Background mid | Deep Lagoon | `#14414D` | Background gradient bottom, panels |
| Surface | Wet Sand | `#1C5360` | Cards/panels over background |
| Foam line | Sea Foam | `#CFE9E4` | Foam accents, faint dividers, parallax line |

### The furnace & hot glass (warm)
| Role | Name | Hex | Use |
|---|---|---|---|
| Heat core | White-Hot | `#FFF4E0` | Hottest glass core, max-heat glow |
| Heat primary | Furnace Amber | `#FF9A3C` | Furnace glow, hot gather, primary warm accent |
| Heat deep | Ember | `#E8541E` | Furnace mouth, ember pips, heat gauge fill |
| Heat shadow | Banked Coal | `#7A2E12` | Cooled-coal shadows, paused dim glow |

### Sea-glass tints (cooled glass / unlockable sand colors)
| Name | Hex | Notes |
|---|---|---|
| Seafoam Green | `#7FD1B9` | Default starting sand color |
| Tide Aqua | `#5FB7D4` | Unlock |
| Bottle Amber | `#C9933F` | Unlock |
| Beach Rose | `#E69AA8` | Unlock |
| Storm Cobalt | `#4F77C2` | Unlock |
| Sea Lavender | `#9C8FD1` | Unlock |

> Cooled glass uses its sand tint at ~70% opacity with a Sea Foam rim highlight to read as translucent glass.

### Functional
| Role | Name | Hex | Use |
|---|---|---|---|
| Primary text | Pearl | `#F3EFE6` | Headings & body on dark surfaces |
| Muted text | Driftwood | `#A7B8B5` | Secondary text, hints, empty states |
| Success / pass | Seafoam Green | `#7FD1B9` | Sea-Worthy+ marks, positive feedback |
| Warning | Ember | `#E8541E` | Low heat, Cracked, low Reheats |
| Top mark | Furnace Amber → White-Hot gradient | — | Master's Mark stamp |

**Gradients:** the standard screen background is a vertical gradient `Tide Night → Deep Lagoon`. The furnace glow is a radial gradient `White-Hot → Furnace Amber → transparent`. Hot glass fills with a vertical gradient from `White-Hot` (top/thin) to its sand tint as heat drops.

---

## 2. Typography

**Font: `Spectral`** (Google Font) — a warm, slightly literary serif with many weights. It reads as artisanal, calm, and handmade — right for a quiet craft game and distinct from typical casual rounded fonts. (Not Fredoka.)

**Bundle for offline use — do not rely on `google_fonts` runtime fetch:**
1. Download these weights into `assets/fonts/`:
   - `Spectral-Regular.ttf` (400)
   - `Spectral-Medium.ttf` (500)
   - `Spectral-SemiBold.ttf` (600)
   - `Spectral-Bold.ttf` (700)
2. Declare in `pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: Spectral
      fonts:
        - asset: assets/fonts/Spectral-Regular.ttf
          weight: 400
        - asset: assets/fonts/Spectral-Medium.ttf
          weight: 500
        - asset: assets/fonts/Spectral-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Spectral-Bold.ttf
          weight: 700
```
3. Reference by family: `TextStyle(fontFamily: 'Spectral', ...)`.

> The font `.ttf` files are the one permitted media exception. No `google_fonts` network calls.

### Type scale
| Token | Size (logical px) | Weight | Use |
|---|---|---|---|
| Display | 40 | 700 | Splash / game title (molten treatment) |
| H1 | 30 | 600 | Screen titles (The Workshop, The Tide Turns) |
| H2 | 22 | 600 | Section headers, commission name |
| Body | 16 | 400 | Paragraphs, ledger text, privacy |
| Button | 18 | 600 | All tappable labels |
| HUD | 14 | 500 | Heat label, shell tally, Reheats |
| Caption | 12 | 500 | Empty states, Tide tags, fine print |

Sizes scale with screen width (see §6). Line height ~1.35 for body. Letter-spacing +0.5 on Button/HUD caps.

---

## 3. Spacing

A single 4-pt scale: **xs 4 · sm 8 · md 16 · lg 24 · xl 32 · xxl 48**. Default screen padding `md` (16) on phones, `lg` (24) on wide. Gaps between stacked controls: `md`. Card inner padding: `lg`.

---

## 4. Layout rules

- **Safe areas:** all interactive elements inside `SafeArea`; keep the bottom `lg` clear of system gesture bars.
- **Touch targets:** minimum 48×48 logical px. The furnace mouth, shelf, ledger, and tool ring on the Workshop are large, forgiving hit zones (≥ 72 px).
- **Hierarchy:** warmth = importance. The single warmest, most-glowing element on any screen is the primary action (furnace mouth, the gather, the forward button).
- **Composition:** screens are scenes, not centered lists (per GDD). Anchor objects to their world position (furnace center-left, shelf right, bench foreground) and let glow guide the eye.
- **One forward action** per result/transition screen; secondary actions are quieter (muted text, no glow).

---

## 5. UI elements (themed)

- **Buttons** = warm "glass tags": rounded-rect (radius 14), fill `Furnace Amber`→`Ember` vertical gradient for primary, soft glow shadow; secondary buttons are outline-only in `Driftwood` with `Pearl` text. Pressed state: brief scale 0.96 + brighter glow + light haptic.
- **Cards / panels** = `Wet Sand` surface, radius 18, subtle inner Sea Foam top rim (1px) to read like sea-worn edges, soft drop shadow over the dark background.
- **Dialogs** (pause, confirm) = centered `Wet Sand` panel with an ember-glow border; dim the scene behind to `Banked Coal` at low opacity.
- **Heat gauge** = vertical capsule on the left, fills `Ember`→`Furnace Amber`→`White-Hot` bottom-up by heat %, with a thin `Sea Foam` **set line** mark near the bottom; pulses gently when low.
- **Match meter** = a small outline shell that fills with `Seafoam Green` as match rises; never flashes or nags.
- **Reheat pips** = small ember dots; spent pips fade to `Banked Coal`.
- **Toggles** (Workbench) = a sliding ember bead in a `Wet Sand` track; on = glowing `Furnace Amber`, off = `Driftwood`.
- **Sliders** (if any, e.g. demo) = `Sea Foam` track, `Furnace Amber` glowing thumb.
- **Icons** = Material Icons or emoji where they fit (🐚 shell tally, 🔥 furnace hint, 📖 ledger), used sparingly; prefer code-drawn glyphs for the furnace, gather, and shelf.

---

## 6. Responsiveness

- Layouts use `LayoutBuilder` / `MediaQuery`; the Workshop scene scales as a whole (fit by height, letterbox with `Tide Night`) so object hit zones stay proportional.
- Type scale multiplies by `clamp(screenWidth / 390, 0.85, 1.25)` so text stays readable on small and large phones.
- The gameplay screen keeps the gather centered with the commission card pinned top and heat gauge pinned left, reflowing margins, never overlapping the gather on narrow screens.
- All touch targets remain ≥ 48 px after scaling; verify on a 360-wide device.

---

## 7. Motion (all code-driven)

- **Furnace glow:** continuous slow opacity/scale flicker (sine, ~2s) on the radial glow.
- **Hot glass:** the gather has a faint heat shimmer (subtle vertical gradient shift) while hot; it visibly stiffens (shimmer slows, color cools) as heat drops.
- **Gestures:** profile edits animate over ~120ms (eased) so shaping feels like soft glass, not snapping.
- **Setting:** on set, a quick `White-Hot` flash cools to the sand tint over ~600ms; medium `HapticFeedback` + soft `SystemSound`.
- **Transitions:** screen changes are warm crossfades (~300ms) through a faint ember tint, not hard cuts.
- **Marks:** the mark stamp scales in from 1.2→1.0 with a glow pulse; Master's Mark adds a brief radial White-Hot bloom.
- **Pause:** scene dims to embers over ~200ms; resume reverses it.

---

## 8. Feedback (no audio/asset files)

- **Haptics** (`HapticFeedback`, gated by *Glass Buzz*): `selectionClick` per shaping gesture; `lightImpact` on button press; `mediumImpact` on set / mark; `heavyImpact` only on Cracked.
- **Sound** (`SystemSound`, gated by *Hearth Hum*): `SystemSound.play(SystemSoundType.click)` on confirm/forward actions and on set. No music, no audio files.

---

## 9. Asset policy (recap)

No image/sprite/audio/animation/video files. Graphics = code shapes/gradients/paths. Icons = Material/Cupertino/emoji. Animations/particles = code. Sound/vibration = `SystemSound` + `HapticFeedback` only. Font = bundled `Spectral` `.ttf`s (offline). Plus one generated launcher icon. Any other custom asset requires explicit user approval.
