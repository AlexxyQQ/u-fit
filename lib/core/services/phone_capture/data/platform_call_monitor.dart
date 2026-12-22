import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../../error/app_exception.dart';
import '../domain/call_monitor.dart';
import '../domain/entities/phone_call.dart';
import '../domain/enums/call_state.dart';
import 'phone_capture_channels.dart';

@LazySingleton(as: ICallMonitor)
class PlatformCallMonitor implements ICallMonitor {
  PlatformCallMonitor();

  @override
  late final Stream<PhoneCall> calls = PhoneCaptureChannels.calls
      .receiveBroadcastStream()
      .map((event) => parse(event: event, now: DateTime.now()))
      .where((call) => call != null)
      .cast<PhoneCall>();

  static PhoneCall? parse({required Object? event, required DateTime now}) {
    if (event is! Map) {
      return null;
    }
    final rawState = event['state'];
    final state = CallState.tryParse(rawState is String ? rawState : null);
    if (state == null) {
      return null;
    }
    final number = event['number'];
    final contactName = event['contactName'];
    return PhoneCall(
      state: state,
      at: now,
      number: number is String && number.isNotEmpty ? number : null,
      contactName: contactName is String && contactName.isNotEmpty
          ? contactName
          : null,
    );
  }

  @override
  Future<bool> endCall() async =>
      await _invoke<bool>(method: 'endCall') ?? false;

  @override
  Future<String?> lookupContact({required String number}) =>
      _invoke<String>(method: 'lookupContact', arguments: number);

  Future<T?> _invoke<T>({required String method, Object? arguments}) async {
    try {
      return await PhoneCaptureChannels.methods.invokeMethod<T>(
        method,
        arguments,
      );
    } on PlatformException catch (e, s) {
      Error.throwWithStackTrace(
        UnknownException(debugMessage: '$method failed', cause: e),
        s,
      );
    } on MissingPluginException catch (e, s) {
      Error.throwWithStackTrace(
        UnknownException(debugMessage: '$method is Android only', cause: e),
        s,
      );
    }
  }
}
