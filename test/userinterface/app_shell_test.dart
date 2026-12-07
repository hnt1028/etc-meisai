import 'package:etc_meisai/application/usecase/settings/delete_all_statement_lines_uc.dart';
import 'package:etc_meisai/application/usecase/settings/import_statement_uc.dart';
import 'package:etc_meisai/userinterface/aggregation/aggregation_providers.dart';
import 'package:etc_meisai/userinterface/aggregation/aggregation_strings.dart';
import 'package:etc_meisai/userinterface/app.dart';
import 'package:etc_meisai/userinterface/app_strings.dart';
import 'package:etc_meisai/userinterface/route_map/route_map_providers.dart';
import 'package:etc_meisai/userinterface/route_map/route_map_strings.dart';
import 'package:etc_meisai/userinterface/settings/settings_providers.dart';
import 'package:etc_meisai/userinterface/settings/settings_strings.dart';
import 'package:etc_meisai/userinterface/statements/statement_list_providers.dart';
import 'package:etc_meisai/userinterface/statements/statement_list_screen.dart';
import 'package:etc_meisai/userinterface/statements/statement_list_strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

Widget _app() {
  final lines = FakeStatementLineIF();
  return ProviderScope(
    overrides: [
      importStatementUCProvider.overrideWithValue(
        ImportStatementUC(
          statement: FakeStatementIF([]),
          statementLines: lines,
        ),
      ),
      deleteAllStatementLinesUCProvider.overrideWithValue(
        DeleteAllStatementLinesUC(statementLines: lines),
      ),
      listRouteMapUCProvider.overrideWithValue(fakeRouteMapUC(lines)),
      aggregateStatementsUCProvider.overrideWithValue(fakeAggregateUC(lines)),
      tileLayerProvider.overrideWithValue(const SizedBox.shrink()),
      listStatementLinesUCProvider.overrideWithValue(fakeListUC(lines)),
    ],
    // ignore: prefer_const_constructors
    child: EtcMeisaiApp(),
  );
}

void main() {
  testWidgets('starts on the statement list', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text(StatementListStrings.title), findsOneWidget);
    expect(find.text(SettingsStrings.importButton), findsNothing);
    expect(find.text(AppStrings.statementsTab), findsOneWidget);
    expect(find.text(AppStrings.routeMapTab), findsOneWidget);
    expect(find.text(AppStrings.aggregationTab), findsOneWidget);
    expect(find.text(AppStrings.settingsTab), findsOneWidget);
  });

  testWidgets('switches between the two screens with the navigation bar', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.routeMapTab));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(RouteMapStrings.title),
      ),
      findsOneWidget,
    );
    expect(find.text(StatementListStrings.title), findsNothing);

    await tester.tap(find.text(AppStrings.aggregationTab));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(AggregationStrings.title),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text(AppStrings.settingsTab));
    await tester.pumpAndSettle();
    expect(find.text(SettingsStrings.importButton), findsOneWidget);

    await tester.tap(find.text(AppStrings.statementsTab));
    await tester.pumpAndSettle();
    expect(find.text(StatementListStrings.title), findsOneWidget);

    // Tapping the tab that is already shown does nothing harmful.
    await tester.tap(find.text(AppStrings.statementsTab));
    await tester.pumpAndSettle();
    expect(find.text(StatementListStrings.title), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  group('on iOS', () {
    testWidgets('uses the glass tab bar and switches screens', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      expect(find.byType(GlassTabBar), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // The labels have a Material above them (else Flutter underlines them).
      expect(
        find.ancestor(
          of: find.text(AppStrings.statementsTab),
          matching: find.byType(Material),
        ),
        findsWidgets,
      );
      // The screens know how much of their bottom the bar covers.
      final context = tester.element(find.byType(StatementListScreen));
      expect(MediaQuery.paddingOf(context).bottom, greaterThanOrEqualTo(60));
      expect(find.text(StatementListStrings.title), findsOneWidget);

      await tester.tap(find.text(AppStrings.settingsTab));
      await tester.pumpAndSettle();
      expect(find.text(SettingsStrings.importButton), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  });
}
