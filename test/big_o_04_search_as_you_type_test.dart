import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/big_o/search_as_you_type.dart';
import 'package:khatwh_lab/big_o/ep04/product.dart' as ex;
import 'package:khatwh_lab/big_o/ep04/search_debounced.dart' as debounced;
import 'package:khatwh_lab/big_o/ep04/search_every_letter.dart' as every;

const _n = 5000;

/// The products, counting every time a screen reads one of them.
class _CountingList<E> extends ListBase<E> {
  _CountingList(this._items);

  final List<E> _items;
  int reads = 0;

  @override
  int get length => _items.length;
  @override
  set length(int v) => throw UnsupportedError('read only');
  @override
  E operator [](int i) {
    reads++;
    return _items[i];
  }

  @override
  void operator []=(int i, E v) => throw UnsupportedError('read only');
}

_CountingList<ex.Product> _products() => _CountingList([
  for (final p in makeCatalog(_n)) ex.Product(p.name, 100 + p.id),
]);

/// Opens [screen] and types [typedWord] one letter at a time, [gap] apart, then waits a second.
/// Returns how many products the screen read while opening and while typing, and how many
/// times it rebuilt with new results.
Future<({int readsOnOpen, int readsWhileTyping, int searches})> _type(
  WidgetTester tester,
  Widget Function(List<ex.Product>) screen, {
  Duration gap = const Duration(milliseconds: 100),
}) async {
  final products = _products();
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen(products))));
  final readsOnOpen = products.reads;
  products.reads = 0;
  var searches = 0;
  widgets.debugOnRebuildDirtyWidget = (element, _) {
    if (element.widget is every.SearchScreen ||
        element.widget is debounced.SearchScreen) {
      searches++;
    }
  };
  for (var i = 1; i <= typedWord.length; i++) {
    await tester.enterText(find.byType(TextField), typedWord.substring(0, i));
    await tester.pump(gap);
  }
  await tester.pump(const Duration(seconds: 1));
  widgets.debugOnRebuildDirtyWidget = null;
  final r = (
    readsOnOpen: readsOnOpen,
    readsWhileTyping: products.reads,
    searches: searches,
  );
  await tester.pumpWidget(const SizedBox());
  return r;
}

void main() {
  final items = makeCatalog(_n);
  final names = prepareNames(items);

  test('typing "laptop" with a search on every letter: the counts the page and post quote', () {
    final w = typeSearchingEveryLetter(items, typedWord);
    expect(typedWord.length, 6);
    expect(w.searches, 6);
    expect(w.checked, 6 * _n); // 30,000 names checked
    expect(
      w.lowered,
      2 * 6 * _n,
    ); // 60,000 toLowerCase: the name and the query, per product, per letter
  });

  test(
    'with debounce and names prepared once: one search, one toLowerCase',
    () {
      final w = typeDebounced(names, typedWord);
      expect(
        names.length,
        _n,
      ); // 5,000 toLowerCase, once, when the screen opens
      expect(w.searches, 1);
      expect(w.checked, _n);
      expect(w.lowered, 1);
    },
  );

  test('both find the same products', () {
    final a = typeSearchingEveryLetter(items, typedWord).hits;
    final b = typeDebounced(names, typedWord).hits;
    expect(b.map((p) => p.id), a.map((p) => p.id));
    expect(a.length, laptops5000); // the page quotes it
    expect(a.every((p) => p.name.toLowerCase().contains(typedWord)), isTrue);
  });

  test('debounce: one search per pause of 300ms or more', () {
    expect(debouncedSearches([100, 100, 100, 100, 100]), 1);
    expect(
      debouncedSearches([350, 350, 350, 350, 350]),
      6,
    ); // a slow typist: every letter searches
    expect(debouncedSearches([100, 100, 400, 100, 100]), 2);
  });

  testWidgets(
    'search on every letter: 6 searches, every one reads all 5,000 products',
    (tester) async {
      final r = await _type(tester, (p) => every.SearchScreen(products: p));
      expect(r.readsOnOpen, 0);
      expect(r.searches, 6);
      expect(r.readsWhileTyping, 6 * _n);
    },
  );

  testWidgets('debounced: one search, and typing reads no product', (
    tester,
  ) async {
    final r = await _type(tester, (p) => debounced.SearchScreen(products: p));
    expect(r.readsOnOpen, _n); // the names lower-cased once
    expect(r.searches, 1);
    expect(r.readsWhileTyping, 0);
  });

  testWidgets(
    'debounced, typed slower than 300ms a letter: it searches on every letter',
    (tester) async {
      final r = await _type(
        tester,
        (p) => debounced.SearchScreen(products: p),
        gap: const Duration(milliseconds: 350),
      );
      expect(r.searches, 6);
    },
  );

  testWidgets('both screens show the first laptop', (tester) async {
    final first = typeDebounced(names, typedWord).hits.first;
    for (final screen in <Widget Function(List<ex.Product>)>[
      (p) => every.SearchScreen(products: p),
      (p) => debounced.SearchScreen(products: p),
    ]) {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: screen(_products()))),
      );
      await tester.enterText(find.byType(TextField), typedWord);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(first.name), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
