import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/big_o/contains.dart';
import 'package:khatwh_lab/big_o/round_trips.dart';
import 'package:khatwh_lab/big_o/search_as_you_type.dart';
import 'package:khatwh_lab/big_o/sort_in_build.dart';
import 'package:khatwh_lab/big_o/when_big_o_doesnt_matter.dart';
import 'package:khatwh_lab/big_o/ep05/cart_item.dart';
import 'package:khatwh_lab/big_o/ep05/cart_list.dart' as plain;
import 'package:khatwh_lab/big_o/ep05/cart_with_index.dart' as indexed;

/// Counts every == a List makes while searching.
class _CountedId {
  _CountedId(this.id);

  final String id;
  static int comparisons = 0;

  @override
  bool operator ==(Object other) {
    comparisons++;
    return other is _CountedId && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

void main() {
  test('a miss in a List of m compares with all m items; a Set compares with at most a few', () {
    for (final m in [smallSize, ...sizes]) {
      final ids = [for (final id in makeIds(m)) _CountedId(id)];
      _CountedId.comparisons = 0;
      expect(ids.contains(_CountedId('not-there')), isFalse);
      expect(_CountedId.comparisons, missComparisons(m), reason: 'List of $m');

      final set = ids.toSet();
      _CountedId.comparisons = 0;
      expect(set.contains(_CountedId('not-there')), isFalse);
      expect(_CountedId.comparisons, lessThanOrEqualTo(1), reason: 'Set of $m');
    }
  });

  test('the queries are half hits, half misses, and List and Set agree', () {
    for (final m in sizes) {
      final ids = makeIds(m);
      final set = ids.toSet();
      final queries = makeQueries(m);
      expect(queries.where(ids.contains).length, 500, reason: 'm=$m');
      expect(queries.where(set.contains).length, 500, reason: 'm=$m');
    }
  });

  test('the measurement runs and counts the same hits on both sides', () {
    final r = measureLookup(smallSize, budgetMs: 5);
    expect(r.listNs, greaterThan(0));
    expect(r.setNs, greaterThan(0));
    expect(r.hits % 500, 0);
  });

  test('lookups to lose a frame: 16ms divided by the time saved per lookup', () {
    expect(lookupsToLoseAFrame(20), 800000);
    expect(lookupsToLoseAFrame(16), 1000000);
    expect(lookupsToLoseAFrame(0), -1);
  });

  test('the series recap quotes what episodes 1 to 4 proved', () async {
    final recap = {for (final r in seriesRecap) r.episode: r};

    expect(recap[1]!.before, totalListComparisons(10000, 200));
    expect(recap[1]!.after, totalSetOperations(10000, 200));

    final orders = makeOrders(50, 12);
    for (final (load, expected) in [(loadOneByOne, recap[2]!.before), (loadInOneRequest, recap[2]!.after)]) {
      final api = SimulatedApi(Duration.zero);
      await load(orders, api, Run());
      expect(api.requests, expected);
    }

    expect(recap[3]!.before, sortByPrice(makeItems(5000)).comparisons * framesPerSecond);
    expect(recap[3]!.after, 0);

    final items = makeCatalog(5000);
    expect(recap[4]!.before, typeSearchingEveryLetter(items, typedWord).lowered);
    expect(recap[4]!.after, typeDebounced(prepareNames(items), typedWord).lowered);
  });

  test('both carts give the same answers', () {
    final a = plain.Cart(), b = indexed.Cart();
    void both(void Function(dynamic c) op) {
      op(a);
      op(b);
    }

    both((c) => c.add(const CartItem('shirt', 1)));
    both((c) => c.add(const CartItem('shoes', 2)));
    both((c) => c.add(const CartItem('cap', 1)));
    both((c) => c.setQuantity('shoes', 3));
    both((c) => c.remove('shirt'));

    for (final id in ['shirt', 'shoes', 'cap', 'bag']) {
      expect(a.find(id)?.quantity, b.find(id)?.quantity, reason: id);
    }
    expect(a.find('shoes')?.quantity, 3);
    expect(a.find('shirt'), isNull);
    expect(a.items.map((i) => i.id), b.items.map((i) => i.id));
  });
}
