import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';

enum WatchFieldKind { toggle, number, choice, time, days, flags }

/// How one number of a [WatchOption] is edited.
class WatchField {
  const WatchField(
    this.kind,
    this.label, {
    this.min = 0,
    this.max = 0,
    this.step = 1,
    this.offset = 0,
    this.choices = const {},
  });

  final WatchFieldKind kind;
  final String label;
  final int min;
  final int max;
  final int step;

  /// Added to a number before it is shown.
  final int offset;

  /// Translation keys by value, or by bit position for flags.
  final Map<int, String> choices;
}

const _on = WatchField(
  WatchFieldKind.toggle,
  LocaleKeys.features_watchControls_enabled,
);
const _window = [
  WatchField(WatchFieldKind.time, LocaleKeys.features_watchControls_from),
  WatchField(WatchFieldKind.time, LocaleKeys.features_watchControls_until),
];
const _goals = [
  WatchField(
    WatchFieldKind.number,
    LocaleKeys.features_watchControls_steps,
    min: 1000,
    max: 50000,
    step: 1000,
  ),
  WatchField(
    WatchFieldKind.number,
    LocaleKeys.features_watchControls_calories,
    min: 50,
    max: 3000,
    step: 50,
  ),
  WatchField(
    WatchFieldKind.number,
    LocaleKeys.features_watchControls_activeMinutes,
    min: 10,
    max: 240,
    step: 10,
  ),
];

extension WatchOptionContent on WatchOption {
  ({String title, List<WatchField> fields}) get content => switch (this) {
    WatchOption.raiseToWake => (
      title: LocaleKeys.features_watchControls_raiseToWake,
      fields: const [_on],
    ),
    WatchOption.raiseToWakeHours => (
      title: LocaleKeys.features_watchControls_raiseToWakeHours,
      fields: _window,
    ),
    WatchOption.doNotDisturb => (
      title: LocaleKeys.features_watchControls_doNotDisturb,
      fields: _window,
    ),
    WatchOption.sedentary => (
      title: LocaleKeys.features_watchControls_sedentary,
      fields: const [_on],
    ),
    WatchOption.sedentaryDetails => (
      title: LocaleKeys.features_watchControls_sedentaryDetails,
      fields: const [
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_intervalMinutes,
          min: 30,
          max: 120,
          step: 15,
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_stepsNeeded,
          min: 10,
          max: 250,
          step: 10,
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_startHour,
          max: 23,
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_endHour,
          max: 23,
        ),
      ],
    ),
    WatchOption.drinkWater => (
      title: LocaleKeys.features_watchControls_drinkWater,
      fields: const [
        _on,
        WatchField(WatchFieldKind.time, LocaleKeys.features_watchControls_from),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_cups,
          min: 1,
          max: 16,
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_intervalMinutes,
          min: 30,
          max: 240,
          step: 30,
        ),
      ],
    ),
    WatchOption.maxHeartRate => (
      title: LocaleKeys.features_watchControls_maxHeartRate,
      fields: const [
        _on,
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_beats,
          min: 100,
          max: 220,
          step: 5,
        ),
      ],
    ),
    WatchOption.heartRateInterval => (
      title: LocaleKeys.features_watchControls_heartRateInterval,
      fields: const [
        WatchField(
          WatchFieldKind.choice,
          LocaleKeys.features_watchControls_every,
          choices: {
            0: LocaleKeys.features_watchControls_off,
            1: LocaleKeys.features_watchControls_minutes5,
            2: LocaleKeys.features_watchControls_minutes10,
            6: LocaleKeys.features_watchControls_minutes30,
            12: LocaleKeys.features_watchControls_minutes60,
          },
        ),
      ],
    ),
    WatchOption.stressMonitoring => (
      title: LocaleKeys.features_watchControls_stressMonitoring,
      fields: const [_on],
    ),
    WatchOption.dailyGoals => (
      title: LocaleKeys.features_watchControls_dailyGoals,
      fields: _goals,
    ),
    WatchOption.trainingDayGoals => (
      title: LocaleKeys.features_watchControls_trainingDayGoals,
      fields: _goals,
    ),
    WatchOption.trainingDays => (
      title: LocaleKeys.features_watchControls_trainingDays,
      fields: const [
        _on,
        WatchField(
          WatchFieldKind.days,
          LocaleKeys.features_watchControls_weekdays,
        ),
      ],
    ),
    WatchOption.temperatureUnit => (
      title: LocaleKeys.features_watchControls_temperatureUnit,
      fields: const [
        WatchField(
          WatchFieldKind.choice,
          LocaleKeys.features_watchControls_unit,
          choices: {
            0: LocaleKeys.features_watchControls_celsius,
            1: LocaleKeys.features_watchControls_fahrenheit,
          },
        ),
      ],
    ),
    WatchOption.powerSaving => (
      title: LocaleKeys.features_watchControls_powerSaving,
      fields: const [_on],
    ),
    WatchOption.cycleReminders => (
      title: LocaleKeys.features_watchControls_cycleReminders,
      fields: const [
        WatchField(
          WatchFieldKind.flags,
          LocaleKeys.features_watchControls_reminders,
          choices: {
            0: LocaleKeys.features_watchControls_periodStart,
            1: LocaleKeys.features_watchControls_fertileStart,
            2: LocaleKeys.features_watchControls_ovulationDay,
            3: LocaleKeys.features_watchControls_fertileEnd,
          },
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_cycleDays,
          min: 20,
          max: 45,
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_periodDays,
          min: 2,
          max: 10,
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_month,
          max: 11,
          offset: 1,
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_day,
          min: 1,
          max: 31,
        ),
        WatchField(
          WatchFieldKind.time,
          LocaleKeys.features_watchControls_remindAt,
        ),
      ],
    ),
    WatchOption.profile => (
      title: LocaleKeys.features_watchControls_profile,
      fields: const [
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_height,
          min: 100,
          max: 220,
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_weight,
          min: 30,
          max: 200,
        ),
        WatchField(
          WatchFieldKind.number,
          LocaleKeys.features_watchControls_age,
          min: 5,
          max: 100,
        ),
        WatchField(
          WatchFieldKind.choice,
          LocaleKeys.features_watchControls_sex,
          choices: {
            0: LocaleKeys.features_watchControls_sexMale,
            1: LocaleKeys.features_watchControls_sexFemale,
          },
        ),
      ],
    ),
  };
}
