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

/// Every comparison either screen makes while sorting. Only the tests read it.
int comparisons = 0;

int byPrice(Product a, Product b) {
  comparisons++;
  return a.price.compareTo(b.price);
}
