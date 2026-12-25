# watch_link

The BLE link to the watch and the MoYoung protocol on top of it.

| File | Role |
|---|---|
| `domain/watch_transport.dart` | `IWatchTransport`: scan, connect, characteristic reads, writes and notifications |
| `domain/watch_session.dart` | `IWatchSession`: handshake phases and raw frames for debugging |
| `domain/watch_protocol.dart` | `IWatchProtocol`: notifications, calls, watch events |
| `domain/watch_face_protocol.dart` | `IWatchFaceProtocol`: face slots and experimental uploads |
| `domain/watch_traffic_log.dart` | `IWatchTrafficLog`: in-memory hex log |
| `domain/watch_keep_alive.dart` | `IWatchKeepAlive`: keeps the process alive while linked, and the battery exemption |
| `data/flutter_blue_plus_watch_transport.dart` | transport on `flutter_blue_plus` |
| `data/watch_gatt_constants.dart` | GATT UUIDs and MTU |
| `data/moyoung/` | frame codec, command queue, handshake, messages, faces, uploads |
| `data/method_channel_watch_keep_alive.dart` | Android foreground service and battery exemption |

See [docs/WATCH_INTEGRATION.md](../../../../docs/WATCH_INTEGRATION.md).
