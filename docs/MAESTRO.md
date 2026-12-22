# End-to-end tests with Maestro

[Maestro](https://maestro.dev) drives the real app on a device or emulator with
small YAML flows. Flows live in `.maestro/flows/`.

| Flow | Checks |
|---|---|
| `01_smoke.yaml` | splash hands over to Home (`home_title`) and both entry points are visible |
| `02_navigation.yaml` | Home -> Watch -> back -> Phone events -> back |

`_shared/launch.yaml` is a helper subflow (cold start + wait for Home).

## Install

- **macOS:** `brew install openjdk@17` then `curl -fsSL "https://get.maestro.mobile.dev" | bash`
- **Windows:** install JDK 17, download `maestro.zip` from the
  [releases page](https://github.com/mobile-dev-inc/maestro/releases), unzip and
  add its `bin` folder to `PATH`.
- Check with `maestro --version`. You also need `adb` (Android SDK platform-tools).

## Run locally (Android)

1. Start an emulator or plug in a device (`adb devices` must list it; unlock the screen and keep it awake).
2. `rps maestro` builds the dev debug APK, installs it and runs all flows.
   The flows use `clearState: true`, which wipes the remembered watch, settings
   and permission grants of the installed app.
3. `rps maestro:fast` skips the build (`--no-build`). `rps maestro:studio` opens Maestro Studio to explore the UI.
4. One flow: `bash scripts/maestro.sh --no-build .maestro/flows/01_smoke.yaml`.

### iOS (macOS only)

Android is the only supported target of this app: the foreground service,
notification listener and call monitor have no iOS implementation.

## Writing flows

- One small flow per user journey, numbered (`04_settings.yaml`), each with `appId`, `launchApp` (`clearState: true`) and a comment.
- Reuse steps via `- runFlow: _shared/<name>.yaml`; helpers start with the same `appId` + `---` header.
- Select widgets by **id**, not by text, so translations don't break flows:
  `tapOn: { id: home_open_watch_button }`.
- **Id convention: `<screen>_<thing>`** (`home_title`, `watch_scan_button`). In Flutter set it
  with `Semantics(identifier: '<id>', child: ...)` — Maestro reads that as the Android
  resource-id / iOS accessibilityIdentifier. A `Key` alone is not visible to Maestro; keep
  the matching `Key` for widget tests.
- Prefer `extendedWaitUntil` over fixed sleeps.

## Why Maestro does not run in GitHub Actions

Emulators on hosted runners are slow and flaky, and they eat free-tier minutes
(Android emulators need Linux with KVM; iOS simulators need pricey macOS minutes).
CI runs format, analyze and unit/widget tests instead. Run Maestro locally before a release:

```
rps maestro        # all flows, on an emulator/device
```
