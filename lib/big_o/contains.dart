/// Big O episode 1: `List.contains` inside a loop vs `Set.contains`.
///
/// The scenario: a store with n products; the user's favorites hold m of them.
/// When the screen opens we mark every product that is a favorite.
///
/// Pure Dart: `dart run bin/big_o_01_contains.dart` runs it in your terminal.
library;

/// Product ids: '0', '1', '2', ...
List<String> makeProductIds(int n) => [for (var i = 0; i < n; i++) '$i'];

/// m favorite ids: '0', '2', '4', ... (every other product).
List<String> makeFavoriteIds(int m) => [for (var i = 0; i < m; i++) '${i * 2}'];

/// ❌ O(n × m): `contains` walks the favorites list for every product.
int countFavoritesWithList(List<String> products, List<String> favoriteIds) =>
    products.where((id) => favoriteIds.contains(id)).length;

/// ✅ O(n + m): build a Set once, then each lookup is a hash check.
int countFavoritesWithSet(List<String> products, List<String> favoriteIds) {
  final favSet = favoriteIds.toSet();
  return products.where((id) => favSet.contains(id)).length;
}

/// How many comparisons `favoriteIds.contains(products[i])` makes with the data above:
/// a favorite id i is found at index i/2; any other id scans all m favorites.
int listComparisonsFor(int i, int m) => i.isEven && i ~/ 2 < m ? i ~/ 2 + 1 : m;

/// How many products are favorites.
int matchCount(int n, int m) {
  final evens = (n + 1) ~/ 2;
  return m < evens ? m : evens;
}

/// Total comparisons of the List version for n products and m favorites.
int totalListComparisons(int n, int m) {
  final k = matchCount(n, m);
  return k * (k + 1) ~/ 2 + (n - k) * m;
}

/// Hash operations of the Set version: m inserts to build it, n lookups.
int totalSetOperations(int n, int m) => m + n;

/// Runs [body] once and returns how long it took.
Duration measure(void Function() body) {
  final sw = Stopwatch()..start();
  body();
  sw.stop();
  return sw.elapsed;
}

/// One side-by-side run for [n] products and [m] favorites.
({Duration list, Duration set, int matches}) race(int n, int m) {
  final products = makeProductIds(n);
  final favorites = makeFavoriteIds(m);
  var matches = 0;
  final setTime = measure(() => matches = countFavoritesWithSet(products, favorites));
  final listTime = measure(() => countFavoritesWithList(products, favorites));
  return (list: listTime, set: setTime, matches: matches);
}

