import 'package:etc_meisai/userinterface/app_strings.dart';
import 'package:etc_meisai/userinterface/common/platform_style.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// The frame around the screens: a bottom navigation bar that switches them.
/// It is a Liquid Glass tab bar on iOS, and a Material bar on the others.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// The height of the glass tab bar, without the safe area.
  static const double _barHeight = 60;

  void _select(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    if (useIosStyle(context)) {
      final media = MediaQuery.of(context);
      // The body goes under the floating bar, and tells the screens how much
      // of its bottom the bar covers, so lists and buttons stay clear of it.
      final covered = media.padding.copyWith(
        bottom: media.padding.bottom + _barHeight,
      );
      // Material gives the tab labels a text style (without it, Flutter
      // draws a yellow double underline under them).
      return Material(
        type: MaterialType.transparency,
        child: GlassScaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          extendBody: true,
          bottomBarHeight: _barHeight,
          body: MediaQuery(
            data: media.copyWith(padding: covered, viewPadding: covered),
            child: navigationShell,
          ),
          bottomBar: GlassTabBar.bottom(
            selectedIndex: navigationShell.currentIndex,
            onTabSelected: _select,
            tabs: const [
              GlassTab(
                icon: Icon(CupertinoIcons.list_bullet),
                label: AppStrings.statementsTab,
              ),
              GlassTab(
                icon: Icon(CupertinoIcons.map),
                label: AppStrings.routeMapTab,
              ),
              GlassTab(
                icon: Icon(CupertinoIcons.chart_bar),
                label: AppStrings.aggregationTab,
              ),
              GlassTab(
                icon: Icon(CupertinoIcons.settings),
                label: AppStrings.settingsTab,
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            label: AppStrings.statementsTab,
          ),
          NavigationDestination(
            icon: Icon(Icons.map),
            label: AppStrings.routeMapTab,
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: AppStrings.aggregationTab,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: AppStrings.settingsTab,
          ),
        ],
      ),
    );
  }
}
