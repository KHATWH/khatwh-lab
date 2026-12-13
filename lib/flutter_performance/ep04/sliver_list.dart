import 'package:flutter/material.dart';

import 'product.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: Text('العروض')),
        SliverList.builder(
          itemCount: products.length,
          itemBuilder: (context, i) => ProductTile(product: products[i]),
        ),
      ],
    );
  }
}
