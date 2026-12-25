# Watch integration

How the app is wired and how the MoYoung BLE protocol plugs into the watch
transport. `MoYoungWatchProtocol` (under `lib/core/services/watch_link/data/moyoung/`)
implements `IWatchProtocol` for notifications, calls, weather, health records,
settings, and watch faces.

## Architecture

```
Android                          core/services                       features
───────                          ─────────────                       ────────
PhoneNotificationListener ─┐
CallStateMonitor ──────────┼─ PhoneBridge ─ phone_capture ────────▶ phone_events
                           │   (channels)   INotificationCapture      PhoneEventsBloc
                           │                ICallMonitor                   │
                           │                                               ▼
                           │                watch_link                IWatchProtocol
WatchLinkService ──────────┘                IWatchKeepAlive           MoYoungWatchProtocol
                                            IWatchTransport ◀───────── (data/moyoung/)
                                            FlutterBluePlus…               ▲
                                                 ▲                         │
                                                 └──── watch_connection ───┘
                                                       WatchConnectionBloc
```

- `watch_connection` owns scanning, connect, disconnect, the remembered watch and
  auto-reconnect. It talks to `IWatchTransport` and never to the protocol.
- `phone_events` owns what is forwarded. It calls `IWatchProtocol` only when the
  matching toggle is on and the link is connected.
- The connection, phone-events and weather blocs are app-wide. `AppServices`
  (`lib/app/background/app_services.dart`) creates and starts them in
  `Bootstrap`, and the widget tree only reads them. `WatchBackgroundSync` syncs
  health with no screen open. See `docs/adr/0006-background-operation.md`.
- The Flutter engine is cached for the whole process (`AppEngine.kt`), so Dart
  keeps running after the activity closes. `WatchLinkService` is a sticky
  `connectedDevice` foreground service that keeps that process alive and, when
  the system recreates the process, starts the Dart entrypoint itself.
  `BootReceiver` restarts it after a reboot or an update.

## Protocol implementation files

All paths are under `lib/core/services/watch_link/`.

| File | Role |
|---|---|
| `data/watch_gatt_constants.dart` | GATT service/characteristic UUIDs, `writeWithoutResponse`, and `preferredMtu` |
| `data/moyoung/moyoung_watch_protocol.dart` | Implements `IWatchProtocol` (and related feature protocols in `data/moyoung/`) |

After changing injectable registrations, run `rps gen` to regenerate dependency injection.

### Protocol contract (`IWatchProtocol`)

```dart
@LazySingleton(as: IWatchProtocol)
class MoYoungWatchProtocol implements IWatchProtocol {
  ...
}
```

| Member | Contract |
|---|---|
| `isImplemented` | Return `true`. This hides the "not sent to the watch yet" card |
| `events` | Broadcast stream. Emit `WatchRejectCallRequested` when the watch asks to reject; `phone_events` then ends the phone call |
| `sendNotification` | Map `WatchAppType` to the watch's own code here, then encode title and body |
| `showIncomingCall` | `name` and `number` may each be empty |
| `endCall` | Clear the watch's ringing screen. It does not touch the phone call |

Throw an `AppException` on failure. The repository turns it into a `Failure` and
the event is listed as failed.

Run any connect-time handshake when `transport.linkStates` reports `connected`.
That is emitted after MTU negotiation, service discovery and notification
subscription, and again after each automatic reconnect. `phone_events` can call
the protocol as soon as it sees `connected`, so queue sends behind the handshake.

The class is a lazy singleton. It is first created when `PhoneEventsBloc` starts,
which is before any connection, so subscribe in the constructor.

## What the transport does not do

Check these against the protocol research before building on them.

- **No chunking.** One `write` call is one ATT write. The protocol class splits
  frames to fit `mtu - 3` or the watch's own limit, and reassembles `incoming`.
- **One write characteristic.** Bulk transfers, such as watch faces, may use
  other characteristics. That needs a new member on `IWatchTransport`.
- **`incoming` is not tagged.** Values from every subscribed characteristic are
  merged into one stream. Subscribe only to characteristics that share a framing,
  or extend the interface.
- **One service.** Write and notify characteristics are looked up inside
  `serviceUuid` only.
- **Manufacturer data only.** `DiscoveredWatch` does not expose advertisement
  service data, and the scan list is unfiltered.
- **No bonding.** The transport never calls `createBond`.

## Phone capture

Domain interfaces are in `lib/core/services/phone_capture/domain/`.

| Native | Dart |
|---|---|
| `PhoneNotificationListener.kt` | `INotificationCapture.notifications` |
| `CallStateMonitor.kt` | `ICallMonitor.calls` (ringing, off hook, idle) |
| `PhoneBridge.kt` `endCall` | `ICallMonitor.endCall()` |

Notifications from this app, ongoing and group-summary notifications, and empty
ones are dropped. `PhoneEventsBloc` also drops an identical repeat within five
seconds. The last 50 events are held in memory only.

## Weather, music, camera and health records

- Weather: `features/weather` asks Open-Meteo for the city the user types and
  sends it on connecting, when the watch asks (command `64`) and on request. The
  free Open-Meteo service is for non-commercial use and needs the on-screen
  credit; a commercial release needs their paid plan or another provider.
- Music buttons: handled by `PhoneEventsBloc` through `IPhoneControls` (media
  keys and media volume). Song title and volume bar are not sent to the watch.
- Camera remote: `features/camera_remote`. Needs `CAMERA`; the plugin's
  microphone and storage permissions are removed in the manifest. Saving to the
  gallery needs Android 10 or later. The screen must be open.
- Health records: `features/health` asks for seven days and keeps thirty on the
  phone; the E500 answers for three. Nothing is shared with Health Connect or any other app.
- Frames and what has been verified: `re-notes/08-commands-to-try.md` in the
  workspace folder.

## Known limits

- After a reboot or a killed process the sticky service restarts the engine
  and reconnects. A force stop (also what some vendors do on swipe-away) ends
  the service until the app is opened. Battery optimisation can still stop it;
  Settings offers the system exemption. Not tested on a device.
- The official ULTIMA Fit app also holds a connection. Android lets both apps
  open the same watch, so close or force-stop the official app before judging
  what the watch does with this app's writes.
- Android only for capture and the foreground service. On iOS the link relies on
  `bluetooth-central`, a pending connect and state restoration. Inside
  LiveContainer a killed guest is not relaunched.

## Building

```bash
fvm flutter build apk --debug --dart-define-from-file=env/dev.json
```

The define file is required: `AppEnv.validate()` rejects a missing `BASE_URL`.

## flutter_blue_plus licence

`flutter_blue_plus` 2.x is free for personal, nonprofit and educational use. Use
by or for a for-profit company needs a paid licence. The transport passes
`License.nonprofit`; change it if that stops being true.

The package also adds a Gradle task that sends the app name, application id and
version to its author on every build. `android/app/build.gradle.kts` disables
that task. Its licence text describes the ping, so re-check that choice if you
buy a licence or distribute the app.
