import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../enums/dashboard_tab.dart';

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _compact = false;
  double _last = 0;

  bool _scrolled(ScrollUpdateNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final y = notification.metrics.pixels;
    if ((y - _last).abs() < 8) {
      return false;
    }
    final compact = y > _last && y > 60;
    _last = y;
    if (compact != _compact) {
      setState(() => _compact = compact);
    }
    return false;
  }

  void _expand() {
    if (_compact) {
      setState(() => _compact = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return AutoTabsRouter(
      routes: [for (final tab in DashboardTab.values) tab.route],
      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.screen,
      transitionBuilder: (context, child, animation) =>
          FadeTransition(opacity: animation, child: child),
      builder: (context, child) {
        final tabs = AutoTabsRouter.of(context);
        return Scaffold(
          extendBody: true,
          body: MediaQuery(
            data: MediaQuery.of(context),
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: _scrolled,
              child: child,
            ),
          ),
          bottomNavigationBar: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) => focused ? _expand() : null,
            child: TabDock(
              identifier: 'home_tab',
              label: LocaleKeys.features_home_navigation.tr(),
              icons: [for (final tab in DashboardTab.values) tab.glyph],
              labels: [for (final tab in DashboardTab.values) tab.label],
              current: tabs.activeIndex,
              compact: _compact,
              onSelected: (index) {
                _last = 0;
                _expand();
                tabs.setActiveIndex(index);
              },
            ),
          ),
        );
      },
    );
  }
}
