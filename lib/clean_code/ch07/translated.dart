import 'dart:io';

import 'api.dart';

/// What can go wrong, in the app's own words. Sealed: a new case must be handled on every screen.
sealed class OrdersFailure implements Exception {
  const OrdersFailure();
}

class NoInternet extends OrdersFailure {
  const NoInternet();
}

class SessionExpired extends OrdersFailure {
  const SessionExpired();
}

class ServerDown extends OrdersFailure {
  const ServerDown();
}

/// ✅ Catches only what it expects, and translates it. A TypeError is our bug, so it is not caught here.
Future<List<Order>> myOrders(FakeApi api) async {
  try {
    return await api.getOrders();
  } on SocketException {
    throw const NoInternet();
  } on HttpFailure catch (e) {
    throw e.code == 401 ? const SessionExpired() : const ServerDown();
  }
}

String messageFor(OrdersFailure failure) => switch (failure) {
  NoInternet() => 'مفيش إنترنت. اتأكد من الاتصال وجرّب تاني',
  SessionExpired() => 'سجّل دخولك تاني عشان تشوف طلباتك',
  ServerDown() => 'عندنا مشكلة دلوقتي. طلباتك محفوظة، جرّب بعد شوية',
};

Future<String> screenText(FakeApi api) async {
  try {
    final orders = await myOrders(api);
    return orders.isEmpty ? 'ماعندكش طلبات لسه' : '${orders.length} طلب';
  } on OrdersFailure catch (failure) {
    return messageFor(failure);
  }
}
