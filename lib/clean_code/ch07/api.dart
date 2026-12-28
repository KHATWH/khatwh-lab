import 'dart:io';

class Order {
  const Order(this.id);
  final int id;
  factory Order.fromJson(Map<String, dynamic> json) => Order(json['id'] as int);
}

/// What the HTTP client throws when the server answers with an error code.
class HttpFailure implements Exception {
  const HttpFailure(this.code);
  final int code;
}

/// Five things that can happen when the "my orders" screen opens.
enum Situation { noOrders, noInternet, sessionExpired, serverDown, fieldRenamed }

/// Stands in for the network: each situation fails the way the real one does.
class FakeApi {
  const FakeApi(this.situation);
  final Situation situation;

  Future<List<Order>> getOrders() async => switch (situation) {
    Situation.noOrders => <Order>[],
    Situation.noInternet => throw const SocketException('Failed host lookup'),
    Situation.sessionExpired => throw const HttpFailure(401),
    Situation.serverDown => throw const HttpFailure(503),
    // The backend renamed `id`: our own bug, and it surfaces as a TypeError.
    Situation.fieldRenamed => [Order.fromJson({'order_id': 7})],
  };
}
