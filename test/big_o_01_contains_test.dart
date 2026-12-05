import 'package:khatwh_lab/big_o/contains.dart';
import 'package:test/test.dart';

void main() {
  test('both versions find the same favorites', () {
    for (final (n, m) in [(10, 3), (1000, 200), (10000, 200)]) {
      final products = makeProductIds(n);
      final favorites = makeFavoriteIds(m);
      expect(countFavoritesWithList(products, favorites), countFavoritesWithSet(products, favorites));
      expect(countFavoritesWithSet(products, favorites), matchCount(n, m));
    }
  });

  test('closed-form comparison count matches the per-item count', () {
    for (final (n, m) in [(1, 1), (7, 3), (10, 50), (1000, 200), (1001, 1001)]) {
      var sum = 0;
      for (var i = 0; i < n; i++) {
        sum += listComparisonsFor(i, m);
      }
      expect(totalListComparisons(n, m), sum, reason: 'n=$n m=$m');
    }
  });

  test('per-item count matches what List.contains really does', () {
    const n = 120, m = 30;
    final favorites = makeFavoriteIds(m);
    for (var i = 0; i < n; i++) {
      final idx = favorites.indexOf('$i');
      expect(listComparisonsFor(i, m), idx == -1 ? m : idx + 1, reason: 'i=$i');
    }
  });

  test('the numbers in the post', () {
    expect(totalListComparisons(10000, 200), 1980100);
    expect(totalSetOperations(10000, 200), 10200);
  });
}
