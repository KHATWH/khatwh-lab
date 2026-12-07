/// Big O episode 5: when Big O doesn't matter.
///
/// `List.contains` is O(m): it compares the id with every item until it finds it.
/// `Set.contains` is O(1): it hashes the id and jumps to its slot. But hashing has a fixed cost,
/// so with a few items the List can be just as fast, or faster. This file measures where the two
/// meet on the device it runs on.
///
/// Pure Dart, no Flutter imports.
library;

/// m product ids: 'product-1000', 'product-1001', ...
List<String> makeIds(int m) => [for (var i = 0; i < m; i++) 'product-${1000 + i}'];

/// 1,000 ids to look up: every other one is in a list of [m], the rest are not.
List<String> makeQueries(int m) => [
      for (var i = 0; i < 1000; i++) i.isEven ? 'product-${1000 + (i * 7919) % m}' : 'product-${900000 + i}',
    ];

/// Comparisons `List.contains` makes for an id that isn't in a list of [m]: all of them.
int missComparisons(int m) => m;

/// The sizes the page measures, from 1 item to 1,024.
const sizes = [1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024];

/// The size the episode talks about: a cart, a favorites list, a user's roles.
const smallSize = 20;

/// Average nanoseconds for one lookup in a List and in a Set of [m] ids, on this device.
/// Each side runs the 1,000 lookups again and again for at least [budgetMs], then divides.
({double listNs, double setNs, int hits}) measureLookup(int m, {int budgetMs = 30}) {
  final ids = makeIds(m);
  final set = ids.toSet();
  final queries = makeQueries(m);
  var hits = 0;

  double perLookupNs(bool Function(String) contains) {
    final sw = Stopwatch()..start();
    var rounds = 0;
    do {
      for (final q in queries) {
        if (contains(q)) hits++;
      }
      rounds++;
    } while (sw.elapsedMilliseconds < budgetMs);
    sw.stop();
    return sw.elapsedMicroseconds * 1000 / (rounds * queries.length);
  }

  // Warm up both, so neither pays for the compiler.
  perLookupNs(ids.contains);
  perLookupNs(set.contains);
  final listNs = perLookupNs(ids.contains);
  final setNs = perLookupNs(set.contains);
  return (listNs: listNs, setNs: setNs, hits: hits);
}

/// How many lookups it takes for a saving of [savedNs] per lookup to add up to one 16ms frame.
int lookupsToLoseAFrame(double savedNs) => savedNs <= 0 ? -1 : (16 * 1000 * 1000 / savedNs).ceil();

/// The fixes of the whole series, each as the numbers its tests prove.
/// Episode 1: comparisons; 2: requests; 3: comparisons in one second of scrolling; 4: toLowerCase calls.
const seriesRecap = [
  (episode: 1, before: 1980100, after: 10200),
  (episode: 2, before: 50, after: 1),
  (episode: 3, before: 4441560, after: 0),
  (episode: 4, before: 60000, after: 1),
];
