import 'package:equatable/equatable.dart';

class MoYoungBinding extends Equatable {
  const MoYoungBinding({
    required this.id,
    required this.code,
    required this.hasCode,
  });

  final List<int> id;
  final int code;
  final bool hasCode;

  static MoYoungBinding? tryParse({required String id, required String code}) {
    final parsedCode = int.tryParse(code);
    if (id.length != 12 ||
        !RegExp(r'^[0-9a-fA-F]{12}$').hasMatch(id) ||
        parsedCode == null ||
        parsedCode < 0 ||
        parsedCode > 999999) {
      return null;
    }
    return MoYoungBinding(
      id: [
        for (var i = 0; i < 12; i += 2)
          int.parse(id.substring(i, i + 2), radix: 16),
      ],
      code: parsedCode,
      hasCode: true,
    );
  }

  String get idHex => id.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  @override
  List<Object?> get props => [id, code, hasCode];
}
