import 'package:flutter/material.dart';

import 'product.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.products});

  final List<Product> products;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Product> results = [];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          // Every letter filters all the products again.
          onChanged: (query) {
            setState(() {
              results = widget.products
                  .where(
                    (p) => p.name.toLowerCase().contains(query.toLowerCase()),
                  )
                  .toList();
            });
          },
        ),
        Expanded(
          child: ListView.builder(
            itemCount: results.length,
            itemBuilder: (_, i) => ProductTile(results[i]),
          ),
        ),
      ],
    );
  }
}
