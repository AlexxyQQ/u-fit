import 'package:bloc_test/bloc_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_weather.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_condition.dart';
import 'package:ultima_companion/features/weather/domain/enums/weather_interval.dart';
import 'package:ultima_companion/features/weather/domain/enums/weather_source.dart';
import 'package:ultima_companion/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:ultima_companion/features/weather/presentation/views/widgets/widgets_exports.dart';

import '../../helpers/test_app.dart';

class _Bloc extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc {}

void main() {
  setUpAll(loadTestTranslations);

  const weather = WatchWeather(
    city: 'Kathmandu',
    condition: WatchCondition.cloudy,
    temperature: 20,
    sunrise: 360,
    sunset: 1080,
    days: [],
  );
  final sentAt = DateTime(2026, 1, 1, 14, 5);

  Future<void> pump(
    WidgetTester tester, {
    required WeatherState state,
    bool locationOff = false,
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: BlocProvider<WeatherBloc>.value(
          value: _Bloc(),
          child: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                WeatherCard(
                  state: state,
                  ready: true,
                  locationOff: locationOff,
                ),
                WeatherScheduleCard(state: state, ready: true),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a sent forecast shows temperature, city and schedule', (
    tester,
  ) async {
    await pump(
      tester,
      state: WeatherState(
        weather: weather,
        sentAt: sentAt,
        sentFrom: WeatherSource.here,
      ),
    );

    expect(find.text('20°C'), findsOneWidget);
    expect(find.text('Kathmandu'), findsOneWidget);
    expect(find.byIcon(Icons.place_outlined), findsOneWidget);
    expect(find.text(DateFormat.Hm().format(sentAt)), findsOneWidget);
    expect(find.text('15:05'), findsOneWidget);
    expect(find.text('More battery'), findsNothing);
  });

  testWidgets('before anything is sent it says so', (tester) async {
    await pump(tester, state: const WeatherState(auto: false));

    expect(find.text('Not sent yet'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Manual'), findsOneWidget);
  });

  testWidgets('location off reads Off', (tester) async {
    await pump(
      tester,
      state: const WeatherState(interval: WeatherInterval.move),
      locationOff: true,
    );

    expect(find.text('Location off'), findsOneWidget);
    expect(find.byIcon(Icons.location_off_outlined), findsOneWidget);
    expect(find.text('Every 5 km'), findsOneWidget);
  });

  testWidgets('fits a small phone at double text size', (tester) async {
    await pump(
      tester,
      state: WeatherState(
        weather: weather,
        sentAt: sentAt,
        interval: WeatherInterval.fiveMinutes,
      ),
      scale: 2,
    );
    await tester.scrollUntilVisible(find.text('More battery'), 100);

    expect(tester.takeException(), isNull);
  });
}
