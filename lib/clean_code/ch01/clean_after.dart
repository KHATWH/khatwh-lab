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

double discountFor(Order order) => switch (order.coupon) {
      'SAVE10' => order.subtotal * 0.10,
      'SAVE20' when order.subtotal > 500 => order.subtotal * 0.20,
      _ => 0,
    };

double shippingFee(Order order) {
  if (order.subtotal >= 1000) return 0;
  return nearbyCities.contains(order.city) ? 30 : 60;
}

double orderTotal(Order order) {
  final afterDiscount = order.subtotal - discountFor(order);
  return (afterDiscount + shippingFee(order)) * (1 + vatRate);
}

String invoiceShippingLine(Order order) {
  return 'الشحن: ${shippingFee(order).round()} جنيه';
}
