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
  late List<Product> _sorted;

  @override
  void initState() {
    super.initState();
    _sorted = [...widget.products]..sort(byPrice);
    _scroll.addListener(() => setState(() => _offset = _scroll.offset));
  }

  @override
  void didUpdateWidget(ProductsScreen old) {
    super.didUpdateWidget(old);
    // Sort again only when the products themselves change.
    if (old.products != widget.products) {
      _sorted = [...widget.products]..sort(byPrice);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Opacity(
          opacity: (1 - _offset / 200).clamp(0, 1),
          child: const Text('الأرخص الأول'),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            itemCount: _sorted.length,
            itemBuilder: (_, i) => ProductTile(_sorted[i]),
          ),
        ),
      ],
    );
  }
}
