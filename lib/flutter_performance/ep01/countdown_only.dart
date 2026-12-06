import 'dart:async';

import 'package:flutter/material.dart';

import 'product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SaleCountdown(),
          for (final p in products) ProductCard(product: p),
        ],
      ),
    );
  }
}

class SaleCountdown extends StatefulWidget {
  const SaleCountdown({super.key});

  @override
  State<SaleCountdown> createState() => _SaleCountdownState();
}

class _SaleCountdownState extends State<SaleCountdown> {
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
    return Text('العرض بيخلص بعد ${clock(_left)}');
  }
}
