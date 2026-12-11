import 'package:flutter/material.dart';

import 'product.dart';

/// Islam Khalil's suggestion in the comments: sort once, and let the scroll offset feed only
/// the header through a ValueNotifier, so the screen never calls setState while scrolling.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, required this.products});

  final List<Product> products;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _scroll = ScrollController();
  final _offset = ValueNotifier<double>(0);
  late List<Product> _sorted;

  @override
  void initState() {
    super.initState();
    _sorted = [...widget.products]..sort(byPrice);
    _scroll.addListener(() => _offset.value = _scroll.offset);
  }

  @override
  void didUpdateWidget(ProductsScreen old) {
    super.didUpdateWidget(old);
    if (old.products != widget.products) {
      _sorted = [...widget.products]..sort(byPrice);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ValueListenableBuilder<double>(
          valueListenable: _offset,
          builder: (_, offset, child) => Opacity(
            opacity: (1 - offset / 200).clamp(0, 1),
            child: child,
          ),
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
