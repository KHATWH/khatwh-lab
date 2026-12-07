import 'dart:async';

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
  late List<(Product, String)> _searchable;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // The names are lower-cased once, not on every letter.
    _searchable = [for (final p in widget.products) (p, p.name.toLowerCase())];
  }

  void _onChanged(String query) {
    // Wait until the user stops typing for 300ms, then search once.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final q = query.toLowerCase();
      setState(() {
        results = [
          for (final (p, name) in _searchable)
            if (name.contains(q)) p,
        ];
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(onChanged: _onChanged),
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
