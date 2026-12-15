class CartItem {
  const CartItem(this.price, this.quantity);

  final double price;
  final int quantity;

  double get total => price * quantity;
}

class Order {
  const Order(this.items, this.city, {this.coupon});

  final List<CartItem> items;
  final String city;
  final String? coupon;

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
}

/// The store's numbers, the ones the business changes: tax, shipping, coupons.
class StoreRules {
  const StoreRules({
    this.vatRate = 0.14,
    this.nearbyCities = const {'cairo', 'giza'},
    this.nearbyShipping = 30,
    this.farShipping = 60,
    this.save10Percent = 10,
    this.save20Percent = 20,
    this.save20Minimum = 500,
  });

  final double vatRate;
  final Set<String> nearbyCities;
  final double nearbyShipping;
  final double farShipping;
  final double save10Percent;
  final double save20Percent;
  final double save20Minimum;
}
