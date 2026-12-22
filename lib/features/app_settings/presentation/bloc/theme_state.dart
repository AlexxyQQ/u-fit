part of 'theme_cubit.dart';

final class ThemeState extends Equatable {
  const ThemeState({this.seedColor, this.soundOn = true});

  final int? seedColor;
  final bool soundOn;

  int get seed => seedColor ?? SeedPreset.orange.argb;

  String get colourName =>
      SeedPreset.values
          .where((preset) => preset.argb == seed)
          .firstOrNull
          ?.title ??
      '#${(seed & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  ThemeState copyWith({int? seedColor, bool? soundOn}) => ThemeState(
    seedColor: seedColor ?? this.seedColor,
    soundOn: soundOn ?? this.soundOn,
  );

  @override
  List<Object?> get props => [seedColor, soundOn];
}
