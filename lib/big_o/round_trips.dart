/// Big O episode 2: `await` inside a loop. The Big O that counts here is round trips to the server.
///
/// The scenario: a screen lists 50 orders, placed by 12 customers. Each order shows its
/// customer's name, so the app needs the 12 customers.
///
/// Pure Dart. How a request travels is passed in: khatwh.com/lab/big-o/2 sends real
/// requests from your device, and the tests and `bin/` use a simulated server.
library;

class Order {
  const Order(this.id, this.customerId);

  final int id;
  final String customerId;
}

class Customer {
  const Customer(this.id, this.name);

  final String id;
  final String name;
}

/// [count] orders spread over [customers] customers: order i belongs to customer c(i % customers + 1).
List<Order> makeOrders(int count, int customers) =>
    [for (var i = 0; i < count; i++) Order(i + 1, 'c${i % customers + 1}')];

/// When one request left and when its answer came back, from the start of the run.
class Trip {
  Trip(this.start);

  final Duration start;
  Duration? end;

  bool get done => end != null;
}

/// Everything one way of loading did: its round trips, in the order they were sent.
class Run {
  final trips = <Trip>[];
  final _clock = Stopwatch();
  Duration? total;

  Duration get now => _clock.elapsed;
  bool get finished => total != null;

  /// Times [request] as one round trip.
  Future<T> trip<T>(Future<T> Function() request) async {
    final t = Trip(_clock.elapsed);
    trips.add(t);
    try {
      return await request();
    } finally {
      t.end = _clock.elapsed;
    }
  }

  Future<T> measure<T>(Future<T> Function() body) async {
    _clock.start();
    try {
      return await body();
    } finally {
      _clock.stop();
      total = _clock.elapsed;
    }
  }
}

/// The server, as the app sees it: one customer per request, or many in one request.
abstract interface class CustomerApi {
  Future<Customer> getCustomer(String id);
  Future<List<Customer>> getCustomers(List<String> ids);
}

/// ❌ One request per order, each waiting for the one before: O(n) round trips, one after another.
Future<Map<int, Customer>> loadOneByOne(List<Order> orders, CustomerApi api, Run run) =>
    run.measure(() async {
      final result = <int, Customer>{};
      for (final order in orders) {
        result[order.id] = await run.trip(() => api.getCustomer(order.customerId));
      }
      return result;
    });

/// 🟡 Still one request per order, but sent together: O(n) round trips that overlap.
Future<Map<int, Customer>> loadAllAtOnce(List<Order> orders, CustomerApi api, Run run) =>
    run.measure(() async {
      final customers = await Future.wait([
        for (final order in orders) run.trip(() => api.getCustomer(order.customerId)),
      ]);
      return {for (var i = 0; i < orders.length; i++) orders[i].id: customers[i]};
    });

/// ✅ The distinct ids in one request: O(1) round trips, then a Map lookup per order.
Future<Map<int, Customer>> loadInOneRequest(List<Order> orders, CustomerApi api, Run run) =>
    run.measure(() async {
      final ids = orders.map((o) => o.customerId).toSet().toList();
      final customers = await run.trip(() => api.getCustomers(ids));
      final byId = {for (final c in customers) c.id: c};
      return {for (final order in orders) order.id: byId[order.customerId]!};
    });

/// A server that answers after [latency], for the tests and the terminal.
class SimulatedApi implements CustomerApi {
  SimulatedApi(this.latency);

  final Duration latency;
  var requests = 0;

  Customer _customer(String id) => Customer(id, 'عميل ${id.substring(1)}');

  @override
  Future<Customer> getCustomer(String id) async {
    requests++;
    await Future<void>.delayed(latency);
    return _customer(id);
  }

  @override
  Future<List<Customer>> getCustomers(List<String> ids) async {
    requests++;
    await Future<void>.delayed(latency);
    return [for (final id in ids) _customer(id)];
  }
}
