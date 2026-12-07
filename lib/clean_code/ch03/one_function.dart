import 'store.dart';

class Checkout {
  const Checkout(this.rules);

  final StoreRules rules;

  double total(Order order) {
    var total = 0.0;
    for (final item in order.items) {
      total += item.price * item.quantity;
    }
    if (order.coupon == 'SAVE10') {
      total -= total * rules.save10Percent / 100;
    } else if (order.coupon == 'SAVE20' && total > rules.save20Minimum) {
      total -= total * rules.save20Percent / 100;
    }
    if (rules.nearbyCities.contains(order.city)) {
      total += rules.nearbyShipping;
    } else {
      total += rules.farShipping;
    }
    return total * (1 + rules.vatRate);
  }
}
