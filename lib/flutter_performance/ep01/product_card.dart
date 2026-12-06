import 'package:flutter/material.dart';

class Product {
  const Product(this.name, this.price);

  final String name;
  final int price;
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(product.name),
        trailing: Text('${product.price} جنيه'),
      ),
    );
  }
}

/// 00:59:59
String clock(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}
