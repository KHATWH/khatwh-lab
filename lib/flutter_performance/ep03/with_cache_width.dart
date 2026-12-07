import 'package:flutter/material.dart';

import 'product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    // The physical pixels the 160 box takes on this screen.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Card(
      child: Column(
        children: [
          Image.network(
            product.photoUrl,
            width: 160,
            height: 120,
            fit: BoxFit.cover,
            cacheWidth: (160 * dpr).round(),
          ),
          Text(product.name),
          Text('${product.price} جنيه'),
        ],
      ),
    );
  }
}
