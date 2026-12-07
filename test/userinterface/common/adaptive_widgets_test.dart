import 'package:etc_meisai/userinterface/common/adaptive_segmented.dart';
import 'package:etc_meisai/userinterface/common/confirm_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

Widget _host(TargetPlatform platform, Widget child) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    final ios = platform == TargetPlatform.iOS;

    group('on $platform', () {
      testWidgets('AdaptiveSegmented shows the choice and reports taps', (
        tester,
      ) async {
        var selected = 'a';
        await tester.pumpWidget(
          _host(
            platform,
            StatefulBuilder(
              builder: (context, setState) => AdaptiveSegmented<String>(
                segments: const [
                  AdaptiveSegment(value: 'a', label: 'First'),
                  AdaptiveSegment(value: 'b', label: 'Second'),
                ],
                selected: selected,
                onChanged: (v) => setState(() => selected = v),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byType(GlassSegmentedControl),
          ios ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(SegmentedButton<String>),
          ios ? findsNothing : findsOneWidget,
        );

        await tester.tap(find.text('Second'));
        await tester.pumpAndSettle();
        expect(selected, 'b');
      });

      testWidgets('showConfirmDialog returns true only when confirmed', (
        tester,
      ) async {
        bool? result;
        await tester.pumpWidget(
          _host(
            platform,
            Builder(
              builder: (context) => TextButton(
                onPressed: () async => result = await showConfirmDialog(
                  context,
                  message: 'Sure?',
                  cancelLabel: 'No',
                  okLabel: 'Yes',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(
          find.byType(CupertinoAlertDialog),
          ios ? findsOneWidget : findsNothing,
        );
        expect(find.byType(AlertDialog), ios ? findsNothing : findsOneWidget);
        await tester.tap(find.text('No'));
        await tester.pumpAndSettle();
        expect(result, isFalse);

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();
        expect(result, isTrue);
      });
    });
  }
}
