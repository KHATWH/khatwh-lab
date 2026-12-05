import 'package:khatwh_lab/big_o/round_trips.dart';
import 'package:test/test.dart';

void main() {
  const latency = Duration(milliseconds: 5);
  final orders = makeOrders(50, 12);

  test('50 orders belong to exactly 12 customers', () {
    expect(orders, hasLength(50));
    expect(orders.map((o) => o.customerId).toSet(), hasLength(12));
  });

  test('the three ways load the same customer for every order', () async {
    final a = await loadOneByOne(orders, SimulatedApi(latency), Run());
    final b = await loadAllAtOnce(orders, SimulatedApi(latency), Run());
    final c = await loadInOneRequest(orders, SimulatedApi(latency), Run());
    for (final o in orders) {
      expect(a[o.id]!.id, o.customerId);
      expect(b[o.id]!.id, o.customerId);
      expect(c[o.id]!.id, o.customerId);
    }
  });

  test('round trips: 50, 50 and 1', () async {
    for (final (load, expected) in [(loadOneByOne, 50), (loadAllAtOnce, 50), (loadInOneRequest, 1)]) {
      final api = SimulatedApi(latency);
      final run = Run();
      await load(orders, api, run);
      expect(api.requests, expected);
      expect(run.trips, hasLength(expected));
      expect(run.trips.every((t) => t.done), isTrue);
    }
  });

  test('one by one waits for each answer; Future.wait sends them all before any comes back', () async {
    final serial = Run();
    await loadOneByOne(orders, SimulatedApi(latency), serial);
    for (var i = 1; i < serial.trips.length; i++) {
      expect(serial.trips[i].start, greaterThanOrEqualTo(serial.trips[i - 1].end!));
    }
    expect(serial.total!, greaterThanOrEqualTo(latency * 50));

    final together = Run();
    await loadAllAtOnce(orders, SimulatedApi(latency), together);
    final firstAnswer = together.trips.map((t) => t.end!).reduce((a, b) => a < b ? a : b);
    expect(together.trips.every((t) => t.start <= firstAnswer), isTrue);
  });
}
