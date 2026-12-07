import 'package:test/test.dart';
import 'package:khatwh_lab/clean_code/ch02/honest_names.dart' as honest;
import 'package:khatwh_lab/clean_code/ch02/lying_name.dart' as lying;
import 'package:khatwh_lab/clean_code/ch02/order.dart';

/// The same 6 carts as chapter 1: (price, quantity) per item.
const _carts = <List<(double, int)>>[
  [(120.0, 1)],
  [(250.0, 2)],
  [(300.0, 1), (100.0, 2)],
  [(999.0, 1)],
  [(500.0, 2)],
  [(1200.0, 1), (35.5, 3)],
];

Order _order(List<(double, int)> cart, String city, String? coupon) =>
    Order([for (final (p, q) in cart) CartItem(p, q)], city, coupon: coupon);

/// 72 orders: 3 cities × 4 coupon cases × 6 carts.
final _orders = [
  for (final city in ['cairo', 'giza', 'alex'])
    for (final coupon in [null, 'SAVE10', 'SAVE20', 'NOPE'])
      for (final cart in _carts) _order(cart, city, coupon),
];

void main() {
  test('both versions charge the same total for all 72 orders', () {
    for (final o in _orders) {
      expect(lying.orderTotal(o), closeTo(honest.orderTotal(o), 1e-9));
    }
  });

  test('the discount line lies in 27 of 72 invoices: every order that got a discount', () {
    final wrong = _orders.where((o) => lying.invoiceDiscountLine(o) != honest.invoiceDiscountLine(o)).toList();
    expect(wrong.length, 27);
    expect(wrong.every((o) => honest.discountAmount(o) > 0), isTrue);
  });

  test('the post example: 1,306.50 with SAVE20', () {
    final o = _order(_carts.last, 'cairo', 'SAVE20');
    expect(o.subtotal, 1306.5);
    expect(lying.invoiceDiscountLine(o), 'الخصم: 20 جنيه');
    expect(honest.invoiceDiscountLine(o), 'الخصم: 261.30 جنيه');
  });
}
