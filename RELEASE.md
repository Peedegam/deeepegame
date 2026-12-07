# Release & Signing (Android)

Signed release builds (APK + AAB) are produced **only** by GitHub Actions — never
locally. The signing keystore lives exclusively in GitHub Secrets; it is never
committed and never printed in logs.

## 1. Generate the signing keystore (one time)

Run the generator for your OS. It asks **only** for company details — it does
**not** read your username, machine name, IP address, location, or any other
system information, and it does not auto-fill anything.

**Windows (PowerShell):**
```powershell
./scripts/generate_keystore.ps1
```

**macOS / Linux:**
```bash
chmod +x scripts/generate_keystore.sh
./scripts/generate_keystore.sh
```

You will be prompted for: company/publisher name, organizational unit,
organization, city, state, country code, key alias, validity (days), and the
store + key passwords.

It produces two git-ignored files in `scripts/`:

| File | Purpose |
|------|---------|
| `tidestudio-upload.jks` | The keystore. Back it up offline. **Losing it means you can never update the app.** |
| `tidestudio-keystore-base64.txt` | Base64 of the keystore, to paste into a GitHub Secret. |

> Requires a JDK on your PATH (for `keytool`). Verify with `keytool -help`.

## 2. Add the GitHub Secrets

Repo → **Settings → Secrets and variables → Actions → New repository secret**.
Add all four:

| Secret name | Value |
|-------------|-------|
| `TIDESTUDIO_KEYSTORE_BASE64` | The full contents of `tidestudio-keystore-base64.txt` |
| `TIDESTUDIO_STORE_PASSWORD` | The keystore (store) password you entered |
| `TIDESTUDIO_KEY_ALIAS` | The key alias you entered (e.g. `tidestudio-upload`) |
| `TIDESTUDIO_KEY_PASSWORD` | The key password you entered |

## 3. Trigger the build

The workflow [`.github/workflows/android-release.yml`](.github/workflows/android-release.yml)
runs automatically on every `push`. You can also trigger it manually:
**Actions → Android Release Build → Run workflow**.

It will:
1. Set up Java 17 + Flutter (stable) and run `flutter pub get`.
2. Decode the keystore from `TIDESTUDIO_KEYSTORE_BASE64` into the build.
3. Write `android/key.properties` from the secrets (used by the release
   signing config in `android/app/build.gradle.kts`).
4. Build a **release-signed** `app-release.apk` and `app-release.aab`.
5. Delete the keystore and `key.properties` (runs even if the build fails).
6. Upload the APK and AAB as workflow artifacts.

Download the artifacts from the finished run:
- `harbor-lights-release-apk` → `app-release.apk`
- `harbor-lights-release-aab` → `app-release.aab` (upload this to Play Console)

## Security notes

- The keystore is decoded only at runtime in CI and removed before the job ends.
- Secrets are passed via the environment and are never echoed to the logs.
- `key.properties`, `*.jks`, `*.keystore`, and the base64 text file are all
  git-ignored.
- Local release builds fall back to debug keys (so `flutter run --release`
  works); the Play-ready, release-signed AAB comes from CI, which always
  supplies the real keystore.
- The keystore generator collects **no** system or personal data — only the
  company/certificate fields you type.
