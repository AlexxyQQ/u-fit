<p align="center">
  <img src="assets/images/logo.png" width="92" alt="U-Fit logo" />
</p>

<h1 align="center">U-Fit</h1>

<p align="center">
  <strong>Privacy-first Flutter companion app for ULTIMA Fit / MoYoung / CRRepa smartwatches.</strong><br />
  Local-only health tracking, custom watch faces, notifications, weather &amp; optional Google Drive backup — no cloud account required.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-blue.svg" alt="License: Apache-2.0" /></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.44.1-02569B?logo=flutter&logoColor=white" alt="Flutter 3.44.1" /></a>
  <img src="https://img.shields.io/badge/Android-Primary-3DDC84?logo=android&logoColor=white" alt="Android: Primary" />
  <img src="https://img.shields.io/badge/iOS-WIP_(Sideload)-555555?logo=apple&logoColor=white" alt="iOS: WIP" />
</p>

<p align="center">
  <a href="#screenshots">Screenshots</a> •
  <a href="#roadmap--status">Roadmap &amp; Status</a> •
  <a href="#quick-start">Quick Start</a> •
  <a href="#signing--github-releases">Releases</a> •
  <a href="#materials--credits">Materials</a> •
  <a href="#license">License</a>
</p>

---

## Screenshots

<table align="center">
  <tr>
    <td align="center">
      <img src="docs/screenshots/dashboard.png" width="210" alt="Watch Dashboard" /><br />
      <sub><strong>Watch Dashboard</strong></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/watch_faces.png" width="210" alt="Watch Faces" /><br />
      <sub><strong>Watch Faces &amp; Studio</strong></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/health.png" width="210" alt="Health Reports" /><br />
      <sub><strong>Health Reports</strong></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/settings.png" width="210" alt="Settings &amp; Backup" /><br />
      <sub><strong>Settings &amp; Drive Backup</strong></sub>
    </td>
  </tr>
</table>

---

## Roadmap &amp; Status

> Tested on **ULTIMA Magnum E500** — Android is daily-driver ready; iOS builds an unsigned `.ipa` for sideloading and still needs physical iPhone testing.

### Done

| Area | Highlights | Platform |
| --- | --- | --- |
| **BLE &amp; Watch Link** | Auto-reconnect, pairing, MoYoung protocol, write circuit breaker, live BLE log | Android · iOS* |
| **Dashboard &amp; Health** | Live face preview, battery/sync, steps, calories, distance, sleep, 5-min HR, 30-min stress, 30-day encrypted cache, BMI &amp; HR zones | Android · iOS* |
| **Watch Faces &amp; Studio** | Slot switching, built-in gallery, photo faces, custom designer (7 local slots), RGB565 dial compiler &amp; BLE upload | Android · iOS* |
| **Settings &amp; Utilities** | Display, alarms, reminders, daily goals, quick contacts, Find My Watch, Open-Meteo weather, camera remote, 6 themes, `en-GB` / `ne-NP` | Android · iOS* |
| **Google Drive Backup** | Optional encrypted snapshot in private `appDataFolder` with atomic journaled restore | Android · iOS* |
| **Notifications, Calls &amp; Media** | Native Kotlin notification listener (per-app filter &amp; sender-only mode), call alerts + reject, music/volume controls, gallery photo save, foreground keep-alive | Android only |

<sub>*Implemented in cross-platform Flutter/Dart; pending verification on physical iOS hardware.</sub>

### Left To Do

- [ ] **Exercise Tab** — Phone workout timer, GPS route tracking, and workout history (`ExerciseTabScreen` is currently a placeholder).
- [ ] **Integrations &amp; Export** — Strava, Apple Health, Google Health Connect, and CSV/GPX data export.
- [ ] **iOS Hardware Validation** — End-to-end BLE pairing, reconnect, face upload, Apple ANCS, and LiveContainer / SideStore testing on a real iPhone.
- [ ] **iOS Native Gaps** — Swift Photo Library save for camera remote and guarding Android-only event channels at startup.
- [ ] **More Watch Models &amp; Firmware** — Support beyond ULTIMA E500 (`466×466` / `0000feea` GATT) and full firmware validation for slot-7 compiled faces.
- [ ] **Background &amp; Store Polish** — Auto-restart forwarding after Android reboot and Play Store / App Store distribution setup.

---

## Quick Start

**Requirements:** [FVM](https://fvm.app/) (Flutter `3.44.1`), Android SDK &amp; JDK 17, Xcode (macOS only for iOS), and [GitHub CLI (`gh`)](https://cli.github.com/) for uploading releases.

```bash
git clone https://github.com/AlexxyQQ/ultima_companion.git
cd ultima_companion

# 1. Install deps & copy local env (never commit env/*.json)
fvm flutter pub get
cp env/dev.example.json env/dev.json
cp env/prod.example.json env/prod.json

# 2. Generate code & locale keys
fvm dart run build_runner build --delete-conflicting-outputs
fvm dart run easy_localization:generate -S assets/translations -s en-GB.json -f keys \
  -O lib/config/constants/gen -o locale_keys.g.dart

# 3. Run
fvm flutter run --dart-define-from-file=env/dev.json
```

> Optional: enable Google Drive backup via [`docs/GOOGLE_DRIVE.md`](docs/GOOGLE_DRIVE.md), or install [`rps`](https://pub.dev/packages/rps) for shorthand commands (`rps run dev`, `rps gen`, `rps check`).

---

## Signing &amp; GitHub Releases

### 1. Android Release Signing (One-Time)
Generate a local keystore and create `android/key.properties` (**both are git-ignored — back them up safely**):

```bash
keytool -genkey -v -keystore android/app/u-fit-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias u-fit
cp android/key.properties.example android/key.properties
# Fill in storePassword, keyPassword, keyAlias=u-fit, storeFile=u-fit-release.jks
```

### 2. Build Signed APK + Unsigned IPA &amp; Publish
[`scripts/release.sh`](scripts/release.sh) builds an obfuscated **signed APK**, an **unsigned iOS IPA** (on macOS, ready for SideStore / LiveContainer / AltStore), and debug symbols, then uploads them to a GitHub Release:

```bash
./scripts/release.sh prod                 # Build APK + IPA & upload to GitHub Release
./scripts/release.sh prod --skip-upload   # Build & package locally in build/release/
./scripts/release.sh prod --android-only  # Signed APK only (add --aab for Play Store)
./scripts/release.sh prod --ios-only      # Unsigned IPA only (macOS + Xcode)
./scripts/release.sh prod --dry-run       # Preview steps without building or uploading
```

---

## Materials &amp; Credits

<details>
<summary><strong>Frameworks, Packages, Assets &amp; References Used</strong></summary>

- **Template &amp; Architecture:** [`flutter_all_template`](https://github.com/AlexxyQQ) (Clean Architecture, BLoC, DI, typed routing, custom lints).
- **Core Stack:** Flutter `3.44.1`, Dart `^3.10.4`, Android Kotlin (`NotificationListenerService`, `TelecomManager`, `AudioManager`, `MediaStore`, foreground service), iOS Swift / CoreBluetooth.
- **Key Packages:** `flutter_bloc`, `get_it`, `injectable`, `auto_route`, `freezed`, `fpdart`, `dio`, `flutter_blue_plus`, `hive_ce`, `cryptography`, `flutter_secure_storage`, `google_sign_in`, `easy_localization`, `camera`, `geolocator`, `audioplayers`, `webview_flutter`, `file_picker`.
- **Assets &amp; Fonts:** `Inter` &amp; `Space Grotesk` ([SIL OFL 1.1](assets/fonts/OFL-Inter.txt)), Tailwind CSS v3.4.17 (MIT, Watch Face Studio), UI sounds synthesized locally via `tool/synth_sounds.dart`.
- **External APIs:** [Open-Meteo](https://open-meteo.com/) (weather &amp; geocoding, non-commercial tier) and optional Google Drive API (`drive.appdata`).
- **Protocol Research:** Independent BLE GATT interoperability analysis of MoYoung / CRRepa on an ULTIMA Magnum E500 ([`docs/WATCH_INTEGRATION.md`](docs/WATCH_INTEGRATION.md)).

</details>

<details>
<summary><strong>Docs, Architecture &amp; Dev Commands</strong></summary>

- [`FOLDER_STRUCTURE.md`](FOLDER_STRUCTURE.md) · [`RULES.md`](RULES.md) · [`CONTRIBUTING.md`](CONTRIBUTING.md) · [`SECURITY.md`](SECURITY.md)
- [`docs/WATCH_INTEGRATION.md`](docs/WATCH_INTEGRATION.md) · [`docs/CODE_SIGNING.md`](docs/CODE_SIGNING.md) · [`docs/GOOGLE_DRIVE.md`](docs/GOOGLE_DRIVE.md) · [`docs/FLAVORS.md`](docs/FLAVORS.md)
- Local checks (`rps.yaml`): `rps check` (lint + gen + format + analyze + test), `rps test`, `rps analyze`, `rps maestro`.

</details>

<details>
<summary><strong>Security, Privacy &amp; Third-Party Notices</strong></summary>

- **Privacy:** Health data stays on-device in AES-256-GCM encrypted Hive storage (`flutter_secure_storage` keys). Notifications/calls go directly from first-party Kotlin channels to the local Flutter engine.
- **`flutter_blue_plus` (v2.x):** Configured with `License.nonprofit` (free for personal, nonprofit, and educational use; commercial use requires a license from its author or swapping the BLE layer).
- **Open-Meteo:** Free non-commercial tier — commercial deployments require an Open-Meteo commercial plan.
- **Health &amp; Hardware Disclaimer:** Provided **"AS IS"** without warranty. Watch metrics are for informational use only and not medical advice.

</details>

---

## License

Licensed under the [**Apache License 2.0**](LICENSE).

<sub><strong>Unofficial App Disclaimer:</strong> U-Fit (<code>ultima_companion</code>) is an independent open-source project and is not affiliated with, endorsed by, or sponsored by ULTIMA Lifestyle, MoYoung, CRRepa / Da Fit, or JieLi. All trademarks belong to their respective owners.</sub>
