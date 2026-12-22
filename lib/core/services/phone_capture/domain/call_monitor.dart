import 'entities/phone_call.dart';

abstract interface class ICallMonitor {
  Stream<PhoneCall> get calls;

  Future<bool> endCall();

  Future<String?> lookupContact({required String number});
}
