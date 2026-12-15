import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/clean_code/line_diff.dart';
import 'package:khatwh_lab/clean_code/ch05/after_change.dart' as changed;
import 'package:khatwh_lab/clean_code/ch05/formatted.dart' as formatted;
import 'package:khatwh_lab/clean_code/ch05/store.dart';
import 'package:khatwh_lab/clean_code/ch05/unformatted.dart' as unformatted;

String _read(String name) => File('lib/clean_code/ch05/$name.dart').readAsStringSync();

Future<bool> _formatClean(String name) async {
  final r = await Process.run(
    'dart',
    ['format', '--output=none', '--set-exit-if-changed', 'lib/clean_code/ch05/$name.dart'],
    runInShell: true,
  );
  return r.exitCode == 0;
}

void main() {
  test('dart format would change the unformatted file, and leaves the other two as they are', () async {
    expect(await _formatClean('unformatted'), isFalse);
    expect(await _formatClean('formatted'), isTrue);
    expect(await _formatClean('after_change'), isTrue);
  });

  test('unformatted and formatted are the same code: same total for every order', () {
    const rules = StoreRules();
    for (final city in ['cairo', 'giza', 'alex']) {
      for (final coupon in [null, 'SAVE10', 'SAVE20', 'NOPE']) {
        for (final subtotal in [120.0, 499.0, 500.0, 501.0, 999.0]) {
          final o = Order([CartItem(subtotal, 1)], city, coupon: coupon);
          expect(unformatted.Checkout(rules).orderTotal(o), formatted.Checkout(rules).orderTotal(o));
        }
      }
    }
  });

  test('the change: an order of exactly 500 with SAVE20 now gets the discount, nothing else moves', () {
    const rules = StoreRules();
    double before(double s, String? c) => formatted.Checkout(rules).discountAmount(Order([CartItem(s, 1)], 'cairo', coupon: c));
    double after(double s, String? c) => changed.Checkout(rules).discountAmount(Order([CartItem(s, 1)], 'cairo', coupon: c));
    expect(before(500, 'SAVE20'), 0);
    expect(after(500, 'SAVE20'), 100);
    for (final s in [120.0, 499.0, 501.0, 999.0]) {
      for (final c in [null, 'SAVE10', 'SAVE20']) {
        expect(after(s, c), before(s, c));
      }
    }
  });

  test('saved into the unformatted file, the one-character change is 19 lines added and 18 removed', () {
    final cost = costOf(diffLines(_read('unformatted'), _read('after_change')));
    expect(cost.added, 19);
    expect(cost.removed, 18);
    expect(cost.touched, 37);
  });

  test('saved into the formatted file, it is the real change: 1 line added, 1 removed', () {
    final diff = diffLines(_read('formatted'), _read('after_change'));
    final cost = costOf(diff);
    expect(cost.added, 1);
    expect(cost.removed, 1);
    expect(diff.singleWhere((l) => l.change == Change.added).text.trim(), "'SAVE20' when order.subtotal >= rules.save20Minimum =>");
  });

  test('git blame after the unformatted save: 19 of the file\'s 26 lines carry the name of who changed one character', () {
    final diff = diffLines(_read('unformatted'), _read('after_change'));
    final lines = diff.where((l) => l.change != Change.removed).length;
    expect(lines, 26);
    expect(diff.where((l) => l.change == Change.added).length, 19);
    // The real change is in there, among the reformatted lines.
    expect(diff.where((l) => l.change == Change.added).map((l) => l.text.trim()), contains("'SAVE20' when order.subtotal >= rules.save20Minimum =>"));
  });
}
