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

  void _select(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    if (useIosStyle(context)) {
      return GlassScaffold(
        body: navigationShell,
        extendBody: false,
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
