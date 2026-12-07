/// Big O episode 4: a search box that filters the whole list on every letter.
///
/// The scenario: a store with n products and a search box. The user types "laptop".
/// Searching on every letter filters all n products 6 times and lower-cases every name
/// (and the query) again each time. Waiting for the user to stop typing (debounce) and
/// lower-casing the names once filters them one time.
///
/// Pure Dart, no Flutter imports.
library;

import 'dart:math';

class Item {
  const Item(this.id, this.name);

  final int id;
  final String name;
}

const _kinds = [
  'Laptop',
  'Phone',
  'Headphones',
  'Charger',
  'Mouse',
  'Keyboard',
  'Monitor',
  'Tablet',
  'Speaker',
  'Camera',
];
const _brands = [
  'Dell',
  'HP',
  'Lenovo',
  'Samsung',
  'Apple',
  'Xiaomi',
  'Anker',
  'Sony',
  'Logitech',
  'Huawei',
];

/// n products named like "Laptop Lenovo 4821", the same names every time (fixed seed).
List<Item> makeCatalog(int n, {int seed = 4}) {
  final rnd = Random(seed);
  return [
    for (var i = 0; i < n; i++)
      Item(
        i,
        '${_kinds[rnd.nextInt(_kinds.length)]} ${_brands[rnd.nextInt(_brands.length)]} ${1000 + rnd.nextInt(9000)}',
      ),
  ];
}

/// What the user types in the episode.
const typedWord = 'laptop';

/// Products in `makeCatalog(5000)` whose name contains [typedWord]. The tests check it.
const laptops5000 = 500;

/// How long the search waits after the last letter.
const debounceMs = 300;

/// The work one or more searches did.
typedef SearchWork = ({
  int searches,
  int lowered,
  int checked,
  List<Item> hits,
});

/// One search the way the ❌ code writes it:
/// `items.where((p) => p.name.toLowerCase().contains(query.toLowerCase()))`.
/// Both toLowerCase calls run once per product.
SearchWork searchNaive(List<Item> items, String query) {
  var lowered = 0;
  var checked = 0;
  final hits = items.where((p) {
    lowered += 2;
    checked++;
    return p.name.toLowerCase().contains(query.toLowerCase());
  }).toList();
  return (searches: 1, lowered: lowered, checked: checked, hits: hits);
}

/// The names lower-cased once, when the products arrive. Counts as [items.length] toLowerCase calls.
List<(Item, String)> prepareNames(List<Item> items) => [
  for (final p in items) (p, p.name.toLowerCase()),
];

/// One search over names lower-cased beforehand: only the query is lower-cased.
SearchWork searchPrepared(List<(Item, String)> names, String query) {
  final q = query.toLowerCase();
  final hits = [
    for (final (p, name) in names)
      if (name.contains(q)) p,
  ];
  return (searches: 1, lowered: 1, checked: names.length, hits: hits);
}

/// Every letter of [typed] searched as it's typed: "l", "la", "lap", … one search each.
SearchWork typeSearchingEveryLetter(List<Item> items, String typed) {
  var searches = 0, lowered = 0, checked = 0;
  var hits = <Item>[];
  for (var i = 1; i <= typed.length; i++) {
    final w = searchNaive(items, typed.substring(0, i));
    searches += w.searches;
    lowered += w.lowered;
    checked += w.checked;
    hits = w.hits;
  }
  return (searches: searches, lowered: lowered, checked: checked, hits: hits);
}

/// [typed] typed without stopping for [debounceMs]: one search on the whole word,
/// over names prepared when the screen opened (those n toLowerCase calls are not counted here).
SearchWork typeDebounced(List<(Item, String)> names, String typed) =>
    searchPrepared(names, typed);

/// How many searches a debounce runs, given the gaps between the letters in milliseconds.
/// A search runs after every gap of [debounceMs] or more, and once after the last letter.
int debouncedSearches(List<int> gapsMs, {int waitMs = debounceMs}) =>
    gapsMs.where((g) => g >= waitMs).length + 1;

/// How long [run] takes, in milliseconds.
double timeMs(void Function() run) {
  final sw = Stopwatch()..start();
  run();
  sw.stop();
  return sw.elapsedMicroseconds / 1000;
}
