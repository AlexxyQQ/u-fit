class EditField {
  const EditField({
    required this.id,
    required this.label,
    this.value,
    this.min = 0,
    this.max = 100000,
    this.scale = 1,
    this.optional = false,
    this.time = false,
  });

  final String id;
  final String label;
  final int? value;
  final int min;
  final int max;
  final double scale;
  final bool optional;
  final bool time;

  String get initialText {
    final stored = value;
    if (stored == null) {
      return '';
    }
    final shown = stored / scale;
    return shown == shown.roundToDouble()
        ? '${shown.round()}'
        : shown.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  int? parse(String text) {
    final number = double.tryParse(text.trim().replaceAll(',', '.'));
    return number == null ? null : (number * scale).round();
  }
}
