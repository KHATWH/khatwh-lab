import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/big_o/sort_in_build.dart';
import 'package:khatwh_lab/big_o/ep03/product.dart' as ex;
import 'package:khatwh_lab/big_o/ep03/sort_in_build.dart' as in_build;
import 'package:khatwh_lab/big_o/ep03/sort_once.dart' as once;

const _n = 5000;
final _products = [for (final p in makeItems(_n)) ex.Product('منتج ${p.id}', p.price)];

/// Opens [screen], then scrolls it for one second at 60 frames a second.
/// Returns how many times the screen built during the scroll and the comparisons its sorts made.
Future<({int builds, int comparisons})> _scrollOneSecond(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
  await tester.pump();
  var builds = 0;
  ex.comparisons = 0;
  widgets.debugOnRebuildDirtyWidget = (element, _) {
    if (element.widget is in_build.ProductsScreen || element.widget is once.ProductsScreen) builds++;
  };
  await tester.timedDrag(
    find.byType(ListView),
    const Offset(0, -3000),
    const Duration(seconds: 1),
    frequency: framesPerSecond.toDouble(),
  );
  widgets.debugOnRebuildDirtyWidget = null;
  final result = (builds: builds, comparisons: ex.comparisons);
  await tester.pumpWidget(const SizedBox());
  return result;
}

void main() {
  final perSort = sortByPrice(makeItems(_n)).comparisons;

  test('one sort of 5,000 products: the comparisons the page quotes', () {
    // Dart's List.sort on these 5,000 prices, counted one by one.
    expect(perSort, phoneComparisons5000);
    final sorted = sortByPrice(makeItems(_n)).sorted;
    for (var i = 1; i < sorted.length; i++) {
      expect(sorted[i - 1].price <= sorted[i].price, isTrue);
    }
  });

  testWidgets('sort in build: every scroll frame sorts all 5,000 again', (tester) async {
    final r = await _scrollOneSecond(tester, in_build.ProductsScreen(products: _products));
    expect(r.builds, framesPerSecond);
    expect(r.comparisons, framesPerSecond * perSort);
  });

  testWidgets('sort once: scrolling sorts nothing', (tester) async {
    final r = await _scrollOneSecond(tester, once.ProductsScreen(products: _products));
    expect(r.builds, framesPerSecond);
    expect(r.comparisons, 0);
  });

  testWidgets('both screens show the cheapest product first', (tester) async {
    for (final screen in [
      in_build.ProductsScreen(products: _products),
      once.ProductsScreen(products: _products),
    ]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
      final cheapest = _products.map((p) => p.price).reduce((a, b) => a < b ? a : b);
      expect(find.text('$cheapest جنيه'), findsWidgets);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
