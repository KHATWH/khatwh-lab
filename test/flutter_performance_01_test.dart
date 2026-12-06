import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/flutter_performance/ep01/countdown_only.dart'
    as countdown_only;
import 'package:khatwh_lab/flutter_performance/ep01/product_card.dart';
import 'package:khatwh_lab/flutter_performance/ep01/whole_screen.dart'
    as whole_screen;

final _products = [for (var i = 1; i <= 20; i++) Product('منتج $i', 100 * i)];

/// Runs [screen] for [seconds] seconds and counts how many times each of our widgets built,
/// by type. Flutter calls debugOnRebuildDirtyWidget for every build in debug mode.
Future<Map<String, int>> _buildsOver(
  WidgetTester tester,
  Widget screen,
  int seconds,
) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
  await tester.pump(
    const Duration(seconds: 1),
  ); // let the first route frame settle
  final counts = <String, int>{};
  widgets.debugOnRebuildDirtyWidget = (element, _) {
    final type = element.widget.runtimeType.toString();
    counts[type] = (counts[type] ?? 0) + 1;
  };
  for (var i = 0; i < seconds; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  widgets.debugOnRebuildDirtyWidget = null;
  await tester.pumpWidget(const SizedBox()); // stops the timer
  return counts;
}

void main() {
  testWidgets(
    'setState on the whole screen: 21 builds a second, 1,260 a minute',
    (tester) async {
      final c = await _buildsOver(
        tester,
        whole_screen.HomeScreen(products: _products),
        60,
      );
      expect(c['HomeScreen'], 60);
      expect(c['ProductCard'], 1200);
      expect(c['HomeScreen']! + c['ProductCard']!, 1260);
    },
  );

  testWidgets('setState in the countdown only: 1 build a second, 60 a minute', (
    tester,
  ) async {
    final c = await _buildsOver(
      tester,
      countdown_only.HomeScreen(products: _products),
      60,
    );
    expect(c['SaleCountdown'], 60);
    expect(c['HomeScreen'], isNull);
    expect(c['ProductCard'], isNull);
  });

  testWidgets("counting Flutter's own widgets inside the cards too", (
    tester,
  ) async {
    int total(Map<String, int> c) => c.values.fold(0, (a, b) => a + b);
    final whole = await _buildsOver(
      tester,
      whole_screen.HomeScreen(products: _products),
      60,
    );
    final only = await _buildsOver(
      tester,
      countdown_only.HomeScreen(products: _products),
      60,
    );
    // Card, ListTile, Text, InkWell...: 672 widgets a second on Flutter 3.47.
    expect(total(whole) ~/ 60, greaterThan(600));
    expect(total(only) ~/ 60, 2); // SaleCountdown and its Text
  });

  testWidgets('both screens show the same countdown', (tester) async {
    for (final screen in [
      whole_screen.HomeScreen(products: _products),
      countdown_only.HomeScreen(products: _products),
    ]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
      await tester.pump(const Duration(seconds: 61));
      expect(find.text('العرض بيخلص بعد 00:58:59'), findsOneWidget);
      expect(find.byType(ProductCard), findsNWidgets(20));
      await tester.pumpWidget(const SizedBox());
    }
  });
}
