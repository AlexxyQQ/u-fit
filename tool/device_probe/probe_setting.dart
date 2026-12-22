class ProbeSetting {
  const ProbeSetting({
    required this.name,
    required this.read,
    required this.write,
    required this.change,
  });

  final String name;
  final Future<List<Object>?> Function() read;
  final Future<void> Function({required List<Object> values}) write;
  final List<Object> Function({required List<Object> original}) change;
}
