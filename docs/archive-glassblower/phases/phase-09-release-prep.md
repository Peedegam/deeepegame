# Phase 09 — Release Prep

- **Status:** pending
- **Depends on:** 08
- **Can run in parallel with:** none (final)

## What
Prepare the game for a clean release build: app identity, generated launcher icon, build configuration, offline/permission sanity, and a final compliance verification.

## Why
The last step from finished game to an installable, Play-Store-safe artifact.

## Scope (build only this)
1. **App identity:** set app name **Tide Glassblower**, a unique application id (e.g. `com.<studio>.tideglassblower`), and version `1.0.0+1`.
2. **Launcher icon:** generate one app launcher icon in code/tooling style (a glowing sea-glass form over the furnace, using the palette). This is the only permitted extra binary; generate sizes for Android (and iOS if targeted). No other image assets.
3. **Permissions audit:** Android manifest declares **no** permissions (no INTERNET, no location, no storage beyond app-private). Confirm nothing pulls them in transitively (no `flame_audio`, no network packages).
4. **Offline check:** the app runs fully with the device in airplane mode; the bundled `Spectral` font loads with no network; no runtime fetches.
5. **Privacy:** confirm The Honest Trade text is accurate and reachable; prepare the same short policy text for the store listing.
6. **Build:** produce a release build (`flutter build appbundle` for Android) and smoke-test the release artifact on a device.
7. **Final compliance:** walk `docs/COMPLIANCE.md` — all 14 checks NO — and confirm the build introduced nothing that flips one to YES.

## Out of scope
- New gameplay, screens, or content. Marketing assets beyond the launcher icon and policy text.

## References
- docs/COMPLIANCE.md — all 14 checks (final gate)
- docs/DESIGN_LANGUAGE.md — §1 palette (icon), §9 asset policy
- docs/GDD.md — §7.11 (privacy text)

## Verify
Release build installs and launches; works in airplane mode; no permissions requested; launcher icon shows correctly; all 14 compliance checks confirmed NO. App name and version correct.

## On completion
- Set Status to done; note app id, version, icon generation method, and the compliance sign-off.
- Update the Phase 09 row in `docs/IMPLEMENTATION_PLAN.md`.
