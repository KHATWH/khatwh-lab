import 'package:flutter/material.dart';

class Product {
  const Product(this.name, this.price);

  final String name;
  final int price;
}

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(product.name),
      trailing: Text('${product.price} جنيه'),
    );
  }
}
