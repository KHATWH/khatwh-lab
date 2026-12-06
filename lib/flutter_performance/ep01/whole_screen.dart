import 'dart:async';

import 'package:flutter/material.dart';

import 'product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.products});

  final List<Product> products;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Duration _left = const Duration(hours: 1);
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _left -= const Duration(seconds: 1));
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Text('العرض بيخلص بعد ${clock(_left)}'),
          for (final p in widget.products) ProductCard(product: p),
        ],
      ),
    );
  }
}
