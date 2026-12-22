import 'dart:ui';

abstract final class SvgPath {
  static final RegExp _token = RegExp(
    r'([MmLlHhVvCcSsQqTtAaZz])|(-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)',
  );

  static const Map<String, int> _arity = {
    'm': 2,
    'l': 2,
    'h': 1,
    'v': 1,
    'c': 6,
    's': 4,
    'q': 4,
    't': 2,
    'a': 7,
    'z': 0,
  };

  static Path parse({required String data}) {
    final path = Path();
    final tokens = _token.allMatches(data).toList();
    var index = 0;
    var command = '';
    var current = Offset.zero;
    var start = Offset.zero;
    Offset? lastCubic;
    Offset? lastQuad;

    while (index < tokens.length) {
      final letter = tokens[index].group(1);
      if (letter != null) {
        command = letter;
        index++;
        if (letter == 'z' || letter == 'Z') {
          path.close();
          current = start;
          lastCubic = lastQuad = null;
          continue;
        }
      } else if (command.isEmpty || command == 'z' || command == 'Z') {
        throw FormatException('Unexpected number in path data', data);
      }
      final lower = command.toLowerCase();
      final count = _arity[lower]!;
      if (index + count > tokens.length) {
        throw FormatException('Incomplete path command $command', data);
      }
      final args = <double>[];
      for (var i = 0; i < count; i++) {
        final number = tokens[index + i].group(2);
        if (number == null) {
          throw FormatException('Expected a number after $command', data);
        }
        args.add(double.parse(number));
      }
      index += count;
      final relative = command == lower;
      final base = relative ? current : Offset.zero;
      Offset point(int at) =>
          Offset(base.dx + args[at], base.dy + args[at + 1]);

      Offset? nextCubic;
      Offset? nextQuad;
      switch (lower) {
        case 'm':
          current = point(0);
          path.moveTo(current.dx, current.dy);
          start = current;
          command = relative ? 'l' : 'L';
        case 'l':
          current = point(0);
          path.lineTo(current.dx, current.dy);
        case 'h':
          current = Offset(base.dx + args[0], current.dy);
          path.lineTo(current.dx, current.dy);
        case 'v':
          current = Offset(current.dx, base.dy + args[0]);
          path.lineTo(current.dx, current.dy);
        case 'c':
          final c1 = point(0);
          final c2 = point(2);
          current = point(4);
          path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, current.dx, current.dy);
          nextCubic = c2;
        case 's':
          final c1 = lastCubic == null ? current : current * 2 - lastCubic;
          final c2 = point(0);
          current = point(2);
          path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, current.dx, current.dy);
          nextCubic = c2;
        case 'q':
          final control = point(0);
          current = point(2);
          path.quadraticBezierTo(
            control.dx,
            control.dy,
            current.dx,
            current.dy,
          );
          nextQuad = control;
        case 't':
          final control = lastQuad == null ? current : current * 2 - lastQuad;
          current = point(0);
          path.quadraticBezierTo(
            control.dx,
            control.dy,
            current.dx,
            current.dy,
          );
          nextQuad = control;
        case 'a':
          final end = point(5);
          _arc(
            path,
            from: current,
            to: end,
            rx: args[0],
            ry: args[1],
            rotation: args[2],
            large: args[3] != 0,
            sweep: args[4] != 0,
          );
          current = end;
      }
      lastCubic = nextCubic;
      lastQuad = nextQuad;
    }
    return path;
  }

  static void _arc(
    Path path, {
    required Offset from,
    required Offset to,
    required double rx,
    required double ry,
    required double rotation,
    required bool large,
    required bool sweep,
  }) {
    if (from == to) {
      return;
    }
    if (rx == 0 || ry == 0) {
      path.lineTo(to.dx, to.dy);
      return;
    }
    path.arcToPoint(
      to,
      radius: Radius.elliptical(rx.abs(), ry.abs()),
      rotation: rotation,
      largeArc: large,
      clockwise: sweep,
    );
  }
}
