import 'store.dart';

class Checkout
{
    const Checkout(this.rules);
    final StoreRules rules;

    double withVat(double amount) => amount*(1+rules.vatRate);

    double shippingFee(String city)
    {
        return rules.nearbyCities.contains(city) ? rules.nearbyShipping : rules.farShipping;
    }

    double orderTotal(Order order) {
        final afterDiscount = order.subtotal-discountAmount(order);
        return withVat(afterDiscount+shippingFee(order.city));
    }

    double discountAmount(Order order) => switch (order.coupon) {
        'SAVE10' => order.subtotal*rules.save10Percent/100,
        'SAVE20' when order.subtotal>rules.save20Minimum => order.subtotal*rules.save20Percent/100,
        _ => 0,
    };
}
