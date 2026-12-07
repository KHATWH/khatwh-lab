import 'package:flutter/material.dart';

import 'product.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.product});

  final Product product;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(widget.product.name),
        QuantityPicker(qty: _qty, onChanged: (q) => setState(() => _qty = q)),
        Text('الإجمالي: ${_qty * widget.product.price} جنيه'),
        const Divider(),
        const InfoRow(
          icon: Icons.local_shipping_outlined,
          title: 'التوصيل',
          subtitle: 'لحد باب البيت',
        ),
        const InfoRow(
          icon: Icons.replay,
          title: 'الاسترجاع',
          subtitle: 'لو المنتج ماعجبكش',
        ),
        const InfoRow(
          icon: Icons.payments_outlined,
          title: 'الدفع',
          subtitle: 'كاش أو كارت عند الاستلام',
        ),
        const InfoRow(
          icon: Icons.support_agent,
          title: 'خدمة العملاء',
          subtitle: 'كلّمنا على واتساب',
        ),
      ],
    );
  }
}
