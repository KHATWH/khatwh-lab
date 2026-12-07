import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/clean_code/one_thing.dart';
import 'package:khatwh_lab/clean_code/ch03/one_function.dart' as one;
import 'package:khatwh_lab/clean_code/ch03/small_functions.dart' as small;
import 'package:khatwh_lab/clean_code/ch03/store.dart';

void main() {
  test('72 orders, and both versions charge the same total for every one, under every rule set', () {
    expect(orders, hasLength(72));
    for (final rules in [const StoreRules(), for (final c in ruleChanges) c.rules]) {
      for (final o in orders) {
        expect(one.Checkout(rules).total(o), closeTo(small.Checkout(rules).orderTotal(o), 1e-9));
      }
    }
  });

  test('both suites pass today: 72 tests and 11 tests', () {
    expect(oneFunctionSuite, hasLength(72));
    expect(smallFunctionsSuite, hasLength(11));
    expect(failing(oneFunctionSuite, const StoreRules()), isEmpty);
    expect(failing(smallFunctionsSuite, const StoreRules()), isEmpty);
  });

  test('the tests each change breaks: the numbers the page and post quote', () {
    String names(List<TestCase> ts) => ts.map((t) => t.name).join(', ');
    final counts = [
      for (final c in ruleChanges)
        (failing(oneFunctionSuite, c.rules).length, names(failing(smallFunctionsSuite, c.rules))),
    ];
    expect(counts, [
      (72, 'withVat(100), orderTotal(SAVE20, cairo)'), // VAT 15%
      (24, 'shippingFee(alex)'), // far shipping 70: the 24 alex orders
      (6, 'discountAmount(SAVE20 on 501)'), // SAVE20 from 1,000: the 999 and 1,000 carts, in 3 cities
      (18, 'discountAmount(SAVE10)'), // SAVE10 15%: 6 carts × 3 cities
    ]);
  });

  test('the failure each suite prints when VAT goes to 15%', () {
    final vat = ruleChanges.first.rules;
    expect(failureMessage(failing(oneFunctionSuite, vat).first, vat), 'total(order 1): expected 171, got 172.50');
    expect(failureMessage(failing(smallFunctionsSuite, vat).first, vat), 'withVat(100): expected 114, got 115');
  });
}
