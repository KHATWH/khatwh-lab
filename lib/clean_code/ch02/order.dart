const vatRate = 0.14;
const nearbyCities = {'cairo', 'giza'};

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

double shippingFee(Order order) {
  return nearbyCities.contains(order.city) ? 30 : 60;
}

/// Money the way the invoice prints it: 20 or 261.30.
String money(double amount) {
  return amount == amount.roundToDouble() ? '${amount.round()}' : amount.toStringAsFixed(2);
}
