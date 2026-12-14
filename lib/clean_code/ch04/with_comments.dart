import 'store.dart';

class Checkout {
  const Checkout(this.rules);

  final StoreRules rules;

  // بيحسب إجمالي الطلب
  double orderTotal(Order order) {
    final afterDiscount = order.subtotal - discountAmount(order);
    return withVat(afterDiscount + shippingFee(order.city));
  }

  // SAVE10: خصم 10%
  // SAVE20: خصم 20% للطلبات فوق 500 جنيه
  double discountAmount(Order order) => switch (order.coupon) {
        'SAVE10' => order.subtotal * rules.save10Percent / 100,
        'SAVE20' when order.subtotal > rules.save20Minimum => order.subtotal * rules.save20Percent / 100,
        _ => 0,
      };

  // القاهرة والجيزة 30 جنيه، وباقي المحافظات 60
  double shippingFee(String city) {
    return rules.nearbyCities.contains(city) ? rules.nearbyShipping : rules.farShipping;
  }

  // ضريبة 14%
  double withVat(double amount) => amount * (1 + rules.vatRate);
}
