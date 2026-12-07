import 'package:flutter/material.dart';

class Product {
  const Product(this.name, this.price);

  final String name;
  final int price;
}

class QuantityPicker extends StatelessWidget {
  const QuantityPicker({super.key, required this.qty, required this.onChanged});

  final int qty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: qty > 1 ? () => onChanged(qty - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        Text('$qty'),
        IconButton(
          onPressed: () => onChanged(qty + 1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// A line of store info: the same on every product page.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: Theme.of(context).textTheme.titleSmall),
      subtitle: Text(subtitle),
    );
  }
}
