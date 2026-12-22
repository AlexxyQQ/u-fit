typedef ProbeAction =
    Future<Object?> Function({required void Function() markWrite});

class ProbeStep {
  const ProbeStep({
    required this.name,
    required this.action,
    this.needsReady = true,
    this.observes = true,
  });

  final String name;
  final ProbeAction action;
  final bool needsReady;
  final bool observes;
}
