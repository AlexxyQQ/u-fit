import 'dart:math';

import 'package:injectable/injectable.dart';

import '../../../../../config/env/app_env.dart';
import '../../../../storage/key_value_stores.dart';
import 'moyoung_binding.dart';
import 'moyoung_commands.dart';

@lazySingleton
class MoYoungBindingStore {
  MoYoungBindingStore({
    required ISecureStore store,
    @ignoreParam String seedId = AppEnv.watchBindId,
    @ignoreParam String seedCode = AppEnv.watchBindCode,
  }) : _store = store,
       _seed = MoYoungBinding.tryParse(id: seedId, code: seedCode);

  final ISecureStore _store;
  final MoYoungBinding? _seed;

  static String keyFor({required String deviceId}) => 'watch.binding.$deviceId';

  Future<MoYoungBinding> load({required String deviceId}) async {
    final parts = (await _store.read(
      key: keyFor(deviceId: deviceId),
    ))?.split(':');
    final saved = parts == null || parts.length != 2
        ? null
        : MoYoungBinding.tryParse(id: parts[0], code: parts[1]);
    return saved ?? _seed ?? _generate();
  }

  Future<void> save({
    required String deviceId,
    required MoYoungBinding binding,
  }) => _store.write(
    key: keyFor(deviceId: deviceId),
    value: '${binding.idHex}:${binding.code}',
  );

  MoYoungBinding _generate() {
    final millis = DateTime.now().millisecondsSinceEpoch;
    final bytes = [
      ...MoYoungCommands.u32be(value: millis >> 32),
      ...MoYoungCommands.u32be(value: millis & 0xffffffff),
    ];
    return MoYoungBinding(
      id: bytes.sublist(2),
      code: Random.secure().nextInt(1000000),
      hasCode: false,
    );
  }
}
