# Google Drive backup

**Settings → Google Drive backup** links a Google account and keeps a copy of the
app's data in that account's Drive. Signing in is optional and used for nothing
else. The only scope is `https://www.googleapis.com/auth/drive.appdata`.

Without the client IDs below the app builds and runs normally; the card says
Google Drive backup is not set up in this build.

No client secret is used. Never commit an OAuth client secret, keystore or
access token. Client IDs are public identifiers, but each set only works for the
app it was registered for, so do not reuse another app's IDs here.

## What you have to supply

| Value | Where it goes |
|---|---|
| iOS client ID | `GOOGLE_IOS_CLIENT_ID` in `env/dev.json` (and `staging.json`, `prod.json`) |
| Web client ID | `GOOGLE_WEB_CLIENT_ID` in the same files (Android only) |
| iOS URL scheme (reversed iOS client ID) | `ios/Flutter/GoogleDrive.local.xcconfig` |
| Android client | Nothing in the app; registered in Google Cloud only |

`ios/Flutter/GoogleDrive.local.xcconfig` is git-ignored and holds one line:

```
GOOGLE_REVERSED_CLIENT_ID = com.googleusercontent.apps.<your-ios-client-prefix>
```

The tracked `ios/Flutter/GoogleDrive.xcconfig` holds a placeholder and includes
that file; `Info.plist` expands it into `CFBundleURLSchemes`. iOS shows Drive as
not set up unless the built `Info.plist` holds the scheme that matches
`GOOGLE_IOS_CLIENT_ID`.

## Google Cloud Console

At [console.cloud.google.com](https://console.cloud.google.com/):

1. **Project.** Project picker → **New project**, or pick one you own.
2. **Drive API.** **APIs & Services → Library** → *Google Drive API* → **Enable**.
3. **Google Auth Platform → Branding** (first time: **Get started**): app name
   `Ultima Companion`, your support email, your developer contact email.
4. **Audience:** user type **External**.
5. **Data Access → Add or remove scopes:** add only
   `https://www.googleapis.com/auth/drive.appdata`, then **Update** and **Save**.
6. **Audience → Publish app**, so the status is **In production**. While it is
   *Testing*, only listed test users can sign in and access expires after 7 days.
7. **Clients → Create client**, three times in this one project:
   - **Web application.** Leave origins and redirect URIs empty. Copy the client
     ID to `GOOGLE_WEB_CLIENT_ID`. Ignore the secret.
   - **iOS.** Bundle ID `com.aayus.ultimaCompanion`. Copy the client ID to
     `GOOGLE_IOS_CLIENT_ID` and the **iOS URL scheme** to
     `GoogleDrive.local.xcconfig`.
   - **Android.** Package name `com.aayus.ultima_companion` (the
     `applicationId` in `android/app/build.gradle.kts`) and the SHA-1 of the
     signing certificate. Create one per signing key you install: debug, release,
     and Play app signing if you publish there.

SHA-1 of the debug key and of your release key:

```sh
cd android && ./gradlew signingReport
```

Then build with the env file:

```sh
flutter run --dart-define-from-file=env/dev.json
```

## Builds that need extra care

- **Codemagic.** `codemagic.yaml` builds with `env/prod.example.json`, so its IPA
  has Drive turned off. To enable it, build with a real env file there and write
  `GoogleDrive.local.xcconfig` before the build.
- **LiveContainer is untested.** Google's sign-in page returns through the app's
  URL scheme, and a host app may neither report this app's `Info.plist` nor
  receive the callback. Install with a signed build if the card stays off.
- **Re-signing tools** that change the bundle ID need an iOS client for the new
  bundle ID.

## What is backed up

Backed up: theme colour, sound, language, onboarding and skipped-permission
choices, health history, weather settings, forwarding settings, watch settings
including profile, goals, alarms and contacts, saved watch faces (seven slots)
and the face drafts an older version saved (nothing opens them now, but they
stay in the backup so older backups still restore), and any encrypted Hive
record that is not listed below.

Left on the phone: sign-in tokens, encryption keys, the analytics identity, queue
and history, logs, the Drive connection itself, the remembered watch and the
watch binding.

The rules live in `lib/features/drive_backup/data/helpers/backup_key_policy.dart`.
`test/unit/features/drive_backup/data/backup_key_inventory_test.dart` fails when
a new storage key or a new persisting file is not covered. Never delete a rule
for a key an older backup may hold, or those backups stop restoring.

## Behaviour

- **File.** `ultima-companion-backup.json.gz` in the hidden `appDataFolder`: a
  format version, a SHA-256 checksum and the data. The five newest are kept, at
  most 32 MiB each. They count against the account's Drive quota. The file is
  not end-to-end encrypted, and Hive records are stored in it decrypted; anyone
  who controls the Google account can read them.
- **Back up automatically** is off by default. When on, it runs about 30 seconds
  after the app starts or returns to the front, at most once an hour, only if
  something changed, and never opens a Google prompt.
- **Restore** asks first, then validates the whole file before writing. It
  replaces the data listed above; nothing is merged. A damaged file or one from
  a newer version changes nothing. The previous data is written to a journal
  first, so a failed or interrupted restore is undone, at the next start if
  needed.
- **After a restore** the app must be closed completely and opened again. On
  Android use **Force stop**: the watch service keeps the app process alive.
- **The watch.** Restore writes only to the phone and queues nothing for the
  watch. Home may then offer to send saved settings that differ from the watch;
  that is a separate tap which writes several settings in a row. Choose **Keep
  the watch's** if the watch has been restarting.
- **Disconnect** signs out and keeps the files in Drive. Revoke access under
  [Google Account → Third-party connections](https://myaccount.google.com/connections).
  Delete the data in Drive on the web: **Settings → Manage apps**.

## Verify on a device

1. Connect an account and tap **Back up now**.
2. Close and reopen the app: the account and last backup time remain.
3. Change the theme colour, restore, restart, and check the old colour is back.
4. Turn off the network: **Back up now** says Drive cannot be reached.

## Troubleshooting

| What you see | Fix |
|---|---|
| "not set up in this build" | Fill the env file and rebuild; on iOS also set the URL scheme. |
| "Google sign-in could not start", `DEVELOPER_ERROR` | Check the Android package name and SHA-1, and that `GOOGLE_WEB_CLIENT_ID` is a Web client of the same project. |
| "Access blocked … verification" | Publish the app, or add the account as a test user. |
| "Google Drive refused access" | Enable the Drive API in the project that owns the clients. |
