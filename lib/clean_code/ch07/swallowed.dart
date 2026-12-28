import 'api.dart';

/// ❌ Every failure becomes "you have no orders".
Future<List<Order>> myOrders(FakeApi api) async {
  try {
    return await api.getOrders();
  } catch (e) {
    return [];
  }
}

Future<String> screenText(FakeApi api) async {
  final orders = await myOrders(api);
  return orders.isEmpty ? 'ماعندكش طلبات لسه' : '${orders.length} طلب';
}
