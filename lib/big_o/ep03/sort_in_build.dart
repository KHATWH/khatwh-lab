import 'package:flutter/material.dart';

import 'product.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, required this.products});

  final List<Product> products;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _scroll = ScrollController();
  double _offset = 0;

  @override
  void initState() {
    super.initState();
    // The header fades as you scroll.
    _scroll.addListener(() => setState(() => _offset = _scroll.offset));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [...widget.products]..sort(byPrice);
    return Column(
      children: [
        Opacity(
          opacity: (1 - _offset / 200).clamp(0, 1),
          child: const Text('الأرخص الأول'),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            itemCount: sorted.length,
            itemBuilder: (_, i) => ProductTile(sorted[i]),
          ),
        ),
      ],
    );
  }
}
