import 'order.dart';

// الخصم
double discount(Order order) => switch (order.coupon) {
      'SAVE10' => 10,
      'SAVE20' when order.subtotal > 500 => 20,
      _ => 0,
    };

double orderTotal(Order order) {
  final afterDiscount = order.subtotal * (1 - discount(order) / 100);
  return (afterDiscount + shippingFee(order)) * (1 + vatRate);
}

// الميزة الجديدة: سطر الخصم في الفاتورة
String invoiceDiscountLine(Order order) {
  return 'الخصم: ${money(discount(order))} جنيه';
}
