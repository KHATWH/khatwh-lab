import 'order.dart';

double discountPercent(Order order) => switch (order.coupon) {
      'SAVE10' => 10,
      'SAVE20' when order.subtotal > 500 => 20,
      _ => 0,
    };

double discountAmount(Order order) {
  return order.subtotal * discountPercent(order) / 100;
}

double orderTotal(Order order) {
  final afterDiscount = order.subtotal - discountAmount(order);
  return (afterDiscount + shippingFee(order)) * (1 + vatRate);
}

// الميزة الجديدة: سطر الخصم في الفاتورة
String invoiceDiscountLine(Order order) {
  return 'الخصم: ${money(discountAmount(order))} جنيه';
}
