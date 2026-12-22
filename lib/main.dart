import 'package:auto_route/auto_route.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'app/observers/route_observer.dart';

Future<void> main() => Bootstrap.run(
  builder: (locator) => App(
    router: locator<RootStackRouter>(),
    navigatorObservers: () => [locator<AppRouteObserver>()],
  ),
);
