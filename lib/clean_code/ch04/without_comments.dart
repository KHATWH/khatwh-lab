import 'store.dart';

class Checkout {
  const Checkout(this.rules);

  final StoreRules rules;

  double orderTotal(Order order) {
    final afterDiscount = order.subtotal - discountAmount(order);
    return withVat(afterDiscount + shippingFee(order.city));
  }

  double discountAmount(Order order) => switch (order.coupon) {
        'SAVE10' => order.subtotal * rules.save10Percent / 100,
        // أكبر من الحد بس، مش يساويه: الطلب اللي على الحد بالظبط مالوش خصم
        'SAVE20' when order.subtotal > rules.save20Minimum => order.subtotal * rules.save20Percent / 100,
        _ => 0,
      };

  double shippingFee(String city) {
    return rules.nearbyCities.contains(city) ? rules.nearbyShipping : rules.farShipping;
  }

  double withVat(double amount) => amount * (1 + rules.vatRate);
}
