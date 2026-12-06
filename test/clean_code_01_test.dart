import 'dart:io';

import 'package:test/test.dart';
import 'package:khatwh_lab/clean_code/line_diff.dart';
import 'package:khatwh_lab/clean_code/ch01/clean_after.dart' as clean_after;
import 'package:khatwh_lab/clean_code/ch01/clean_before.dart' as clean_before;
import 'package:khatwh_lab/clean_code/ch01/messy_after.dart' as messy_after;
import 'package:khatwh_lab/clean_code/ch01/messy_before.dart' as messy_before;

String _src(String name) => File('lib/clean_code/ch01/$name.dart').readAsStringSync();

/// The same carts, in both shapes.
final _carts = [
  for (final city in ['cairo', 'giza', 'alex'])
    for (final coupon in [null, 'SAVE10', 'SAVE20', 'NOPE'])
      for (final items in [
        [(120.0, 1)],
        [(250.0, 2)],
        [(300.0, 1), (100.0, 2)],
        [(999.0, 1)],
        [(500.0, 2)],
        [(1200.0, 1), (35.5, 3)],
      ])
        (city: city, coupon: coupon, items: items),
];

List<Map<String, dynamic>> _maps(List<(double, int)> items) => [
      for (final (p, q) in items) {'p': p, 'q': q},
    ];

void main() {
  test('before the feature, messy and clean give the same totals and invoice lines', () {
    for (final c in _carts) {
      final order = clean_before.Order([for (final (p, q) in c.items) clean_before.CartItem(p, q)], c.city, coupon: c.coupon);
      expect(messy_before.calc(_maps(c.items), c.coupon, c.city), closeTo(clean_before.orderTotal(order), 1e-9), reason: '$c');
      expect(messy_before.invoiceLine(_maps(c.items), c.city), clean_before.invoiceShippingLine(order));
    }
  });

  test('after the feature, both ship free from 1,000 and still agree', () {
    for (final c in _carts) {
      final order = clean_after.Order([for (final (p, q) in c.items) clean_after.CartItem(p, q)], c.city, coupon: c.coupon);
      expect(messy_after.calc(_maps(c.items), c.coupon, c.city), closeTo(clean_after.orderTotal(order), 1e-9), reason: '$c');
      expect(messy_after.invoiceLine(_maps(c.items), c.city), clean_after.invoiceShippingLine(order));
      expect(clean_after.shippingFee(order), order.subtotal >= 1000 ? 0 : (c.city == 'alex' ? 60 : 30));
    }
  });

  test('diff: unchanged text gives no changes, and every line is accounted for', () {
    final same = diffLines('a\nb\n', 'a\nb\n');
    expect(same.every((l) => l.change == Change.same), isTrue);
    final d = diffLines('a\nb\nc', 'a\nx\nc\nd');
    expect([for (final l in d) '${l.change.name[0]}${l.text}'], ['sa', 'rb', 'ax', 'sc', 'ad']);
  });

  test('what the free-shipping feature cost in each version', () {
    final messy = costOf(diffLines(_src('messy_before'), _src('messy_after')));
    final clean = costOf(diffLines(_src('clean_before'), _src('clean_after')));
    expect(clean.added, 1);
    expect(clean.removed, 0);
    expect(clean.declarations, ['shippingFee']);
    expect(messy.declarations, ['calc', 'invoiceLine']);
    expect((messy.added, messy.removed), (12, 4));
    // ignore: avoid_print
    print('messy +${messy.added} -${messy.removed} ${messy.declarations} | clean +${clean.added} -${clean.removed} ${clean.declarations}');
  });
}
