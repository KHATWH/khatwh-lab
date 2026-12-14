import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/clean_code/ch04/comment_drift.dart';
import 'package:khatwh_lab/clean_code/ch04/store.dart';
import 'package:khatwh_lab/clean_code/ch04/with_comments.dart' as commented;
import 'package:khatwh_lab/clean_code/ch04/without_comments.dart' as plain;

void main() {
  test('every comment the page checks is word for word in its example file, and none is missing', () {
    String commentsIn(String path) =>
        File(path).readAsLinesSync().map((l) => l.trim()).where((l) => l.startsWith('//')).join('\n');
    expect(commentsIn('lib/clean_code/ch04/with_comments.dart'), withComments.map((c) => c.text).join('\n'));
    expect(commentsIn('lib/clean_code/ch04/without_comments.dart'), withoutComments.map((c) => c.text).join('\n'));
  });

  test('both files charge the same total, today and after every change', () {
    for (final s in steps) {
      for (final city in ['cairo', 'giza', 'alex']) {
        for (final coupon in [null, 'SAVE10', 'SAVE20', 'NOPE']) {
          for (final subtotal in [120.0, 500.0, 501.0, 999.0, 1000.0, 1306.5]) {
            final o = Order([CartItem(subtotal, 1)], city, coupon: coupon);
            expect(commented.Checkout(s.rules).orderTotal(o), closeTo(plain.Checkout(s.rules).orderTotal(o), 1e-9));
          }
        }
      }
    }
  });

  test('every comment is true today', () {
    expect(lying(withComments, const StoreRules()), isEmpty);
    expect(lying(withoutComments, const StoreRules()), isEmpty);
    expect(withComments, hasLength(5));
    expect(withoutComments, hasLength(1));
  });

  test('after each change: how many comments lie, and which', () {
    expect([for (final s in steps) lying(withComments, s.rules).length], [0, 1, 2, 3, 4]);
    expect([for (final s in steps) lying(withoutComments, s.rules).length], [0, 0, 0, 0, 0]);
    expect(lying(withComments, steps.last.rules).map((c) => c.text), [
      '// SAVE10: خصم 10%',
      '// SAVE20: خصم 20% للطلبات فوق 500 جنيه',
      '// القاهرة والجيزة 30 جنيه، وباقي المحافظات 60',
      '// ضريبة 14%',
    ]);
    // The one that is still "true" says nothing the function name doesn't.
    expect(withComments.where((c) => c.kind == CommentKind.repeatsCode).single.text, '// بيحسب إجمالي الطلب');
  });

  test('one order priced from the comments vs by the code: the numbers the page and post quote', () {
    expect(money(totalByComments()), '979.49');
    expect(money(totalByCode(steps.last.rules)), '1,229.35');
  });
}
