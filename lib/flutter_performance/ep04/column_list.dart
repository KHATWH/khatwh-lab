import 'package:flutter/material.dart';

import 'product.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          for (final p in products) ProductTile(product: p),
        ],
      ),
    );
  }
}
