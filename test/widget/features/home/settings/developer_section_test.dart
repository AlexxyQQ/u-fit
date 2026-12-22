import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/home/presentation/enums/dashboard_link.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/developer_section.dart';

import '../../../helpers/test_app.dart';

class _MockRouter extends Mock implements StackRouter {}

class _FakeRoute extends Fake implements PageRouteInfo<dynamic> {}

void main() {
  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(_FakeRoute());
  });

  testWidgets('Watch test row opens the watch test route', (tester) async {
    final router = _MockRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: StackRouterScope(
            controller: router,
            stateHash: 0,
            child: const SingleChildScrollView(
              child: DeveloperSettingsSection(),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('settings_group_developer')));
    await tester.pumpAndSettle();

    expect(find.textContaining('For development and support'), findsOneWidget);
    await tester.tap(find.byKey(Key(DashboardLink.watchTest.identifier)));
    verify(() => router.push<Object?>(any())).called(1);
  });
}
