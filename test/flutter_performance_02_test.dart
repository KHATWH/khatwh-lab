import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/flutter_performance/ep02/product.dart';
import 'package:khatwh_lab/flutter_performance/ep02/with_const.dart'
    as with_const;
import 'package:khatwh_lab/flutter_performance/ep02/without_const.dart'
    as without_const;

const _product = Product('سماعة بلوتوث', 850);

/// Opens [page], taps + [taps] times and counts every widget that built during the taps, by
/// type. Flutter calls debugOnRebuildDirtyWidget for every build in debug mode.
Future<Map<String, int>> _buildsOver(
  WidgetTester tester,
  Widget page, {
  int taps = 1,
}) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: page)));
  await tester.pump();
  final counts = <String, int>{};
  widgets.debugOnRebuildDirtyWidget = (element, _) {
    final type = element.widget.runtimeType.toString();
    counts[type] = (counts[type] ?? 0) + 1;
  };
  for (var i = 0; i < taps; i++) {
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
  }
  widgets.debugOnRebuildDirtyWidget = null;
  await tester.pumpWidget(const SizedBox());
  return counts;
}

int _total(Map<String, int> c) => c.values.fold(0, (a, b) => a + b);

void main() {
  testWidgets(
    'without const: every tap builds the page, the picker and the 4 InfoRows',
    (tester) async {
      final c = await _buildsOver(
        tester,
        const without_const.ProductPage(product: _product),
        taps: 10,
      );
      expect(c['ProductPage'], 10);
      expect(c['QuantityPicker'], 10);
      expect(c['InfoRow'], 40);
      expect(c['Divider'], 10);
    },
  );

  testWidgets('with const: the InfoRows and the Divider never build again', (
    tester,
  ) async {
    final c = await _buildsOver(
      tester,
      const with_const.ProductPage(product: _product),
      taps: 10,
    );
    expect(c['ProductPage'], 10);
    expect(c['QuantityPicker'], 10);
    expect(c['InfoRow'], isNull);
    expect(c['Divider'], isNull);
  });

  testWidgets(
    "every widget, Flutter's own included: 230 a tap, then 112 with const",
    (tester) async {
      final without = await _buildsOver(
        tester,
        const without_const.ProductPage(product: _product),
      );
      final withConst = await _buildsOver(
        tester,
        const with_const.ProductPage(product: _product),
      );
      // Counted on Flutter 3.47. Another Flutter version can build a few more or fewer of its own.
      expect(_total(without), 230);
      expect(_total(withConst), 112);
      expect(_total(without) - _total(withConst), 118);
    },
  );

  testWidgets('both pages show the same total', (tester) async {
    for (final page in [
      const without_const.ProductPage(product: _product),
      const with_const.ProductPage(product: _product),
    ]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: page)));
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.pump();
      expect(find.text('الإجمالي: 2550 جنيه'), findsOneWidget);
      expect(find.byType(InfoRow), findsNWidgets(4));
      await tester.pumpWidget(const SizedBox());
    }
  });
}
