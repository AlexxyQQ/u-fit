# 0006. Keep the watch link and syncing alive without a screen

The watch link, notification and call forwarding, weather and health sync
must not depend on a screen. `AppServices` (`lib/app/background`) owns the
connection, phone-events and weather blocs and starts them in `Bootstrap`
before `runApp`. The widget tree receives them with `BlocProvider.value`, so a
headless process builds the same services as a visible one.
`WatchBackgroundSync` syncs health when the session becomes ready, every
15 minutes while it stays ready, and on any later session event that finds a
sync overdue. Both go through use cases.

The BLE transport does not retry from a Dart timer. After a drop it leaves a
pending connect (`autoConnect: true`): Android's Bluetooth stack and
CoreBluetooth keep it alive in the background and report the watch's return
as a BLE event. On iOS, `restoreState` opts into CoreBluetooth state
restoration. iOS suspends Dart timers, so anything that must run there is
driven by those events and never by a timer alone.

On Android, `WatchLinkService` is a sticky foreground service
(`connectedDevice`). When the system recreates the process, the service
starts the Dart entrypoint on the cached engine, so reconnecting and
forwarding resume before the app is opened. `BootReceiver` restarts it after a
reboot or an update when a watch was linked (`KeepAliveState`). Battery
optimisation can still stop it, so Settings offers the system exemption.

Limits we accept. Android: a force stop, or a vendor "swipe away" that
force-stops, ends the service until the app is opened; vendor autostart
lists have no API. iOS: a relaunch by state restoration works only for an app
installed on its own; inside LiveContainer the host process hosts the guest
and the guest is not relaunched. Weather by location needs foreground
location on iOS, so only city weather runs in the background there.
We add no silent audio, location or other keep-alive tricks.
