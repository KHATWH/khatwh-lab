import 'package:flutter/material.dart';

class Product {
  const Product(this.name, this.price);

  final String name;
  final int price;
}

class ProductTile extends StatelessWidget {
  const ProductTile(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(product.name),
      trailing: Text('${product.price} جنيه'),
    );
  }
}
