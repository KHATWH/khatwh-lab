// ignore_for_file: avoid_print
// Big O episode 1 in your terminal: dart run bin/big_o_01_contains.dart
//
// A store with n products; the user's favorites hold 200 of them. When the screen opens we mark
// every product that is a favorite, once with List.contains and once with a Set.
import 'package:khatwh_lab/big_o/contains.dart';

void main() {
  const m = 200;
  race(2000, m); // Warm-up, so the first row isn't paying for the JIT.

  print('Marking favorites: n products, $m favorites\n');
  print('products  List comparisons  Set operations  List time  Set time   same result');
  for (final n in [1000, 5000, 10000, 20000]) {
    final r = race(n, m);
    print('${_n(n).padRight(10)}'
        '${_n(totalListComparisons(n, m)).padRight(18)}'
        '${_n(totalSetOperations(n, m)).padRight(16)}'
        '${_ms(r.list).padRight(11)}'
        '${_ms(r.set).padRight(11)}'
        '${r.matches} matches');
  }
  print('\nThe fix: final favSet = favoriteIds.toSet(); then favSet.contains(p.id).');
}

String _ms(Duration d) => '${(d.inMicroseconds / 1000).toStringAsFixed(2)} ms';

String _n(int v) => v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');
