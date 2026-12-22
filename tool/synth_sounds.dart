import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

void main() => SynthSounds.run();

enum Wave { sine, triangle }

final class Tone {
  const Tone({
    required this.wave,
    required this.from,
    required this.to,
    required this.glide,
    required this.gain,
    required this.decay,
    required this.length,
    this.start = 0,
  });

  final Wave wave;
  final double from;
  final double to;
  final double glide;
  final double gain;
  final double decay;
  final double length;
  final double start;

  double sampleAt({required double time, required double phase}) {
    final level = gain * pow(0.001 / gain, min(time, decay) / decay);
    final shape = switch (wave) {
      Wave.sine => sin(phase),
      Wave.triangle => 2 / pi * asin(sin(phase)),
    };
    return level * shape;
  }

  double frequencyAt({required double time}) =>
      from * pow(to / from, min(time, glide) / glide);
}

abstract final class SynthSounds {
  static const int rate = 44100;

  static final Map<String, List<Tone>> cues = {
    'thock': const [
      Tone(
        wave: Wave.sine,
        from: 135,
        to: 48,
        glide: 0.055,
        gain: 0.18,
        decay: 0.06,
        length: 0.065,
      ),
    ],
    'detent': const [
      Tone(
        wave: Wave.triangle,
        from: 1850,
        to: 640,
        glide: 0.014,
        gain: 0.12,
        decay: 0.016,
        length: 0.018,
      ),
    ],
    'click': const [
      Tone(
        wave: Wave.triangle,
        from: 2200,
        to: 900,
        glide: 0.015,
        gain: 0.1,
        decay: 0.017,
        length: 0.019,
      ),
    ],
    'chime': [
      for (final (index, note) in [523.25, 659.25, 783.99].indexed)
        Tone(
          wave: Wave.sine,
          from: note,
          to: note,
          glide: 1,
          gain: 0.07,
          decay: 0.35,
          length: 0.36,
          start: index * 0.05,
        ),
    ],
  };

  static void run() {
    Directory('assets/sounds').createSync(recursive: true);
    for (final MapEntry(key: name, value: tones) in cues.entries) {
      final samples = render(tones: tones);
      File('assets/sounds/$name.wav').writeAsBytesSync(wav(samples: samples));
      stdout.writeln(
        '$name: ${samples.length} samples, peak '
        '${samples.map((s) => s.abs()).reduce(max).toStringAsFixed(3)}',
      );
    }
  }

  static List<double> render({required List<Tone> tones}) {
    final end = tones.map((tone) => tone.start + tone.length).reduce(max);
    final samples = List<double>.filled((end * rate).ceil(), 0);
    for (final tone in tones) {
      var phase = 0.0;
      final first = (tone.start * rate).round();
      final count = (tone.length * rate).round();
      for (var i = 0; i < count && first + i < samples.length; i++) {
        final time = i / rate;
        samples[first + i] += tone.sampleAt(time: time, phase: phase);
        phase += 2 * pi * tone.frequencyAt(time: time) / rate;
      }
    }
    return samples;
  }

  static Uint8List wav({required List<double> samples}) {
    final data = ByteData(44 + samples.length * 2)
      ..setUint32(0, 0x52494646)
      ..setUint32(4, 36 + samples.length * 2, Endian.little)
      ..setUint32(8, 0x57415645)
      ..setUint32(12, 0x666d7420)
      ..setUint32(16, 16, Endian.little)
      ..setUint16(20, 1, Endian.little)
      ..setUint16(22, 1, Endian.little)
      ..setUint32(24, rate, Endian.little)
      ..setUint32(28, rate * 2, Endian.little)
      ..setUint16(32, 2, Endian.little)
      ..setUint16(34, 16, Endian.little)
      ..setUint32(36, 0x64617461)
      ..setUint32(40, samples.length * 2, Endian.little);
    for (final (index, sample) in samples.indexed) {
      data.setInt16(
        44 + index * 2,
        (sample.clamp(-1, 1) * 32767).round(),
        Endian.little,
      );
    }
    return data.buffer.asUint8List();
  }
}
