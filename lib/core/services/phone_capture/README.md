# phone_capture

Android-only capture of phone events, exposed as pure Dart interfaces.

| Interface | Native side |
|---|---|
| `INotificationCapture` | `PhoneNotificationListener` (a `NotificationListenerService`) |
| `ICallMonitor` | `CallStateMonitor` (`PHONE_STATE` broadcast, `TelecomManager.endCall`) |

Channels are registered once on the process-wide Flutter engine
(`PhoneBridge.kt`). The README at the project root explains why this is native
Kotlin and not a package.
