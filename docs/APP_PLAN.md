# App plan: design system, onboarding, then the rest

Design source: [`a.html`](../a.html). Code rules: [`RULES.md`](../RULES.md).
Targets: Android and iOS 15+. Personal use. On iOS it is sideloaded into
LiveContainer, with no Apple Developer account.

## Starting point

- The watch features already work in code on Android: connection, notifications and
  calls, faces, settings, health history, weather, camera remote.
- The UI is stock Material: blue seed, a Home screen of buttons, no onboarding.
- So most of this plan is new UI over existing use cases and blocs. New logic is
  limited to onboarding, the profile, the app colour, iOS support and Exercise.

## Order

| # | Phase | Depends on |
|---|---|---|
| 1 | Design system (**done**) | |
| 2 | iOS bring-up (started) | Codemagic build, real iPhone |
| 3 | Onboarding (built, see below) | 1, and 2 for the iOS step list |
| 4 | Tab shell and Watch tab | 3 |
| 5 | Faces tab | 4 |
| 6 | Settings tab and child pages | 4 |
| 7 | Exercise | 4 |
| 8 | Connected apps, automatic weather | 6, 7 |

One PR per numbered step inside a phase. `rps check` passes before each.

## Phase 1: Design system

Built:

- **Tokens** in `core/presentation/design/`: spacing, radius, durations and the
  detent, wind and swing curves. Space Grotesk and Inter are bundled.
- **Colour** in `app/theme/`: every role is a standard `ColorScheme` slot, so
  shared widgets never import `app/`. `primary` is the readable accent,
  `primaryContainer` the button fill, `tertiary` success, `secondary` data.
- **App colour**: six presets, saved in `AppPreferences`, applied by `ThemeCubit`.
  No picker for it appears in the app until onboarding.
- **Themed**: primary and secondary buttons, card, toast, app bar.
- **Widgets**: `SegmentedChoice`, `ProgressDots`, `PermissionRow`,
  `SelectionTile`, `SeedPicker`, `WatchPreview`, `TickRing`.
- **Motion**: the six characters from `a.html`. Tick (`StepCurve`, `TickRing`,
  `ActivityRing`), Detent (`Notch`, `SegmentedChoice`), Wind (`WindTurn` on a
  face change, `HourStrike` when setup completes), Arc (`ArcEntrance`), Lub-dub
  (`Beat`), Sweep (`SweepReveal`). Also `Pusher`, `DrawCheck`, the eight-mark
  tap spark (`SparkSplashFactory`, set in the theme), 140 ms fade between
  screens (router) and a 260 ms sheet rise. Reduced motion honours both
  platform settings.
- **Feedback**: `core/services/feedback` plays the mockup's four cues (thock,
  detent, click, chime) with a matching haptic. Sounds come from
  `tool/synth_sounds.dart`, follow the "Sounds" setting (home app bar, saved in
  `AppPreferences.soundOn`), mix with music and respect the silent switch.
  Widgets call `FeedbackScope.cue`.

Left for the screens that need them: tab dock, report bars. Older feature
screens (watch settings, phone events) get the spark and fade but no cues until
they are rebuilt in phase 4.

## Phase 2: iOS bring-up

### How it is installed

`codemagic.yaml` has one manual workflow that builds an unsigned IPA. Push the
repo, connect it at codemagic.io, run **iOS unsigned IPA**, download the IPA and
add it in LiveContainer. The workflow has never been run.

LiveContainer's own `Info.plist` declares Bluetooth (also in the background),
camera, photos and location, so those are available to the app. Its limits:

- No HealthKit for guest apps, so **no Apple Health**.
- No remote push or app extensions (the app uses neither).
- Permissions apply to every app inside LiveContainer.
- If iOS closes LiveContainer, or you open a different app in it, expect the
  watch link to drop. Untested.

### Work

Done:

- The Android-only keep-alive no longer makes connecting fail on iOS.
- `Info.plist` declares only what the app uses, with real purpose strings and the
  `bluetooth-central` background mode.
- The Codemagic workflow.

Left (none of this has run on an iPhone):

1. `PhoneEventsBloc` subscribes to Android-only channels at start. Skip on iOS.
2. A watch already connected to the iPhone does not advertise. Add
   `FlutterBluePlus.systemDevices` with the watch service UUID to the scan.
3. Add `IPlatformCapabilities` in `core/services/` so screens ask "can this phone
   forward notifications?" instead of checking the platform.

| Feature | iOS |
|---|---|
| Connect, settings, faces, health, weather | expected to work, untested |
| Notifications and calls on the watch | apps cannot read them. Works only if the E500 supports Apple's ANCS: **test this** |
| Reject call, app filter, sender-only | not possible from the app: hide |
| Watch music buttons | hide, unless the watch controls iOS music itself |
| Camera remote | needs a small Swift handler to save the photo |

Test on the iPhone: scan, pair, reconnect after backgrounding, ANCS, face upload,
writes longer than 20 bytes.

## Phase 3: Onboarding

Built, never run on a phone. Left:

- Step 5 draws its six faces in Flutter (`WatchDialPainter`) and sends the chosen
  one to face 7 on Finish: a still background plus HH:MM digits, no hands or
  live values. Never tried on the E500.
- No metric/imperial choice on step 4, and no "setup complete" animation.
- The profile stays where watch settings already kept it (preferences, not
  `EncryptedHiveStore`), so there is no `features/profile`.

### Flow

```
Splash -> hasOnboarded? -> yes: Home (tabs from phase 4)
                        -> no:  Onboarding -> "Watch ready" -> Home
```

| Step | Android | iOS | Reuses |
|---|---|---|---|
| 1 Find your watch | yes | yes | `WatchConnectionBloc` |
| 2 Permissions | yes | skipped (only Bluetooth, asked in step 1) | permission use cases |
| 3 Calls and messages | switches | ANCS instructions, or skipped if ANCS fails | `PhoneEventsBloc` |
| 4 About you | yes | yes | step goal and units use cases |
| 5 Watch face | yes | yes | `InstallCustomFaceUseCase` |
| 6 Review | yes | yes | |

The progress dots follow the steps that exist on that phone.

### Behaviour the mockup now shows

- One connection state. The app starts unpaired; only a successful scan connects.
  **Skip for now** and **Finish** never do.
- The progress dots are not tappable. A review card opens its step, and the button
  there returns to review.
- A forwarding switch stays off until its permission is granted; tapping it asks.
- Every screen that needs the watch shows the same banner when there is none.

### Changes from the mockup

- Step 1 asks for Bluetooth before scanning; scanning cannot work without it.
- Step 1 lists compatible watches, because a scan can find more than one.
- Step 2 has no Location row. Nothing built uses it yet.
- Step 3 has no sample app list. Apps appear after their first notification.
- Step 4 sends height, weight, age and sex with command `0x12`. It is defined but
  never tried on the E500: test it, and if the watch ignores it, change the
  "used for distance and calories" line.
- Step 5 says that it replaces what is in face slot 7.

### Code

```
features/onboarding/
  domain/        enums/onboarding_step.dart, usecases/get_onboarding_steps_use_case.dart
  presentation/  bloc/ (cubit + state), routes/, views/{screens,widgets}/
features/profile/
  data/ domain/ presentation/   UserProfile, stored with EncryptedHiveStore
features/app_settings/          + set onboarded use case
```

- One route; the steps are widgets inside it. Footer: Back and one primary button.
- Android back and the Back button go to the previous step (`PopScope`).
- A review card jumps to its step and returns to review.
- Face upload: show the percentage on review. On failure offer Retry and finish
  without the face.
- Layout scrolls when text is large or the screen is short; otherwise the hero
  grows into the spare height.
- Strings in `en-GB.json` and `ne-NP.json`. `Key` and `Semantics.identifier` on
  every control.

### Tests

Cubit test for the step list per platform and navigation; widget test for the
flow including Skip; update `splash_navigation_test.dart` and the Maestro launch
flow, which both expect to land on Home.

## Phases 4 to 8: the rest of the app

- **4 Shell and Watch tab.** Shell built (2026-12-11): `HomeScreen` is an
  `AutoTabsRouter` at `/home/{watch,faces,exercise,settings}` with the `TabDock`
  from `a.html`. Each tab is a placeholder (`TabPlaceholder`) that links to the
  screens that already work, so nothing became unreachable; the Sounds switch
  lives on Settings. Still to do: Watch tab content (connection, current face,
  Health today, report pages with sorting).
- **5 Faces.** Restyle slots, photo face, saved designs and the designer. Saved
  designs show no numbers (the seven stored slots are not watch faces); replace and
  delete ask first; the designer has Undo.
- **6 Settings.** Collapsed groups. Watch settings, alarms, goals, contacts, app colour; child pages
  for notifications, weather, camera, About you (BMI and ranges hidden under 18),
  watch test. Replace the placeholder permission strings ("Camera Permission
  Title").
- **7 Exercise.** New feature recorded by the phone: timer, GPS route, history.
  Needs background location on both platforms. The tab shows a placeholder
  until this ships.
- **8 Later.** CSV/GPX export first, then Health Connect (Android) and Strava;
  weather by location on a timer.

Not planned: blood pressure, blood oxygen, brightness, vibration, always-on
display, wearing hand (unproven or ignored by the watch).

## Decided

- Personal use only, so the non-profit Bluetooth licence and the free weather
  tier are fine.
- Watch face artwork stays as drawn; the app colour themes only the app.
- iOS is sideloaded through LiveContainer.
