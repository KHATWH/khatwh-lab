/// Clean Code episode 3 (chapter 3, Functions): one function that does everything, or small
/// functions that each do one thing. The business changes one rule; how many tests break, and does
/// a failing test say what changed?
///
/// Both test suites are written against today's rules (their expected numbers are recorded with
/// [StoreRules] defaults), then run against the changed rules. Pure Dart, no Flutter imports.
library;

import 'ch03/one_function.dart' as one;
import 'ch03/small_functions.dart' as small;
import 'ch03/store.dart';

const cities = ['cairo', 'giza', 'alex'];
const coupons = <String?>[null, 'SAVE10', 'SAVE20', 'NOPE'];

/// The same 6 carts as chapters 1 and 2: (price, quantity) per item.
const carts = <List<(double, int)>>[
  [(120.0, 1)],
  [(250.0, 2)],
  [(300.0, 1), (100.0, 2)],
  [(999.0, 1)],
  [(500.0, 2)],
  [(1200.0, 1), (35.5, 3)],
];

Order makeOrder(List<(double, int)> cart, String city, String? coupon) =>
    Order([for (final (p, q) in cart) CartItem(p, q)], city, coupon: coupon);

/// All 72 orders: 3 cities × 4 coupon cases × 6 carts.
final orders = [
  for (final city in cities)
    for (final coupon in coupons)
      for (final cart in carts) makeOrder(cart, city, coupon),
];

/// One test: its name, what it checks, and the number it expects under today's rules.
class TestCase {
  TestCase(this.name, this.run) : expected = run(const StoreRules());

  final String name;
  final double Function(StoreRules rules) run;
  final double expected;

  bool passesWith(StoreRules rules) => (run(rules) - expected).abs() < 1e-9;
}

String _money(double v) {
  final s = v.toStringAsFixed(2);
  return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
}

/// What the test runner prints when [t] fails.
String failureMessage(TestCase t, StoreRules rules) =>
    '${t.name}: expected ${_money(t.expected)}, got ${_money(t.run(rules))}';

/// The one-function checkout can only be tested whole: one test per order, each a full total.
final oneFunctionSuite = [
  for (var i = 0; i < orders.length; i++)
    TestCase('total(order ${i + 1})', (r) => one.Checkout(r).total(orders[i])),
];

/// The small functions are tested one by one, plus one test that they add up.
final smallFunctionsSuite = () {
  final big = makeOrder(carts.last, 'cairo', null); // 1,306.50
  Order withCoupon(String? c, [List<(double, int)>? cart]) => makeOrder(cart ?? carts.last, 'cairo', c);
  return [
    TestCase('discountAmount(no coupon)', (r) => small.Checkout(r).discountAmount(big)),
    TestCase('discountAmount(SAVE10)', (r) => small.Checkout(r).discountAmount(withCoupon('SAVE10'))),
    TestCase('discountAmount(SAVE20)', (r) => small.Checkout(r).discountAmount(withCoupon('SAVE20'))),
    TestCase('discountAmount(SAVE20 on 500)', (r) => small.Checkout(r).discountAmount(withCoupon('SAVE20', carts[1]))),
    TestCase('discountAmount(SAVE20 on 501)', (r) => small.Checkout(r).discountAmount(withCoupon('SAVE20', [(501.0, 1)]))),
    TestCase('discountAmount(NOPE)', (r) => small.Checkout(r).discountAmount(withCoupon('NOPE'))),
    TestCase('shippingFee(cairo)', (r) => small.Checkout(r).shippingFee('cairo')),
    TestCase('shippingFee(giza)', (r) => small.Checkout(r).shippingFee('giza')),
    TestCase('shippingFee(alex)', (r) => small.Checkout(r).shippingFee('alex')),
    TestCase('withVat(100)', (r) => small.Checkout(r).withVat(100)),
    TestCase('orderTotal(SAVE20, cairo)', (r) => small.Checkout(r).orderTotal(withCoupon('SAVE20'))),
  ];
}();

/// A change the business asks for, in words and as new rules.
typedef RuleChange = ({String label, StoreRules rules});

const ruleChanges = <RuleChange>[
  (label: 'الضريبة بقت 15%', rules: StoreRules(vatRate: 0.15)),
  (label: 'شحن المحافظات البعيدة بقى 70 جنيه', rules: StoreRules(farShipping: 70)),
  (label: 'SAVE20 بقى للطلبات فوق 1,000 جنيه', rules: StoreRules(save20Minimum: 1000)),
  (label: 'SAVE10 بقى 15%', rules: StoreRules(save10Percent: 15)),
];

/// The tests in [suite] that fail once [rules] are in force.
List<TestCase> failing(List<TestCase> suite, StoreRules rules) => [
      for (final t in suite)
        if (!t.passesWith(rules)) t,
    ];
