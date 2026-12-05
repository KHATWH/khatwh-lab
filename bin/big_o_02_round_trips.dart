// ignore_for_file: avoid_print
// Big O episode 2 in your terminal: dart run bin/big_o_02_round_trips.dart [ms per round trip]
//
// A screen lists 50 orders from 12 customers and needs each order's customer. The server here is
// simulated: every request takes the same time to come back (100 ms unless you pass another value).
// For real round trips from your device, open khatwh.com/lab/big-o/2.
import 'package:khatwh_lab/big_o/round_trips.dart';

Future<void> main(List<String> args) async {
  final latency = Duration(milliseconds: args.isEmpty ? 100 : int.parse(args.first));
  final orders = makeOrders(50, 12);

  print('50 orders from 12 customers, ${latency.inMilliseconds} ms per round trip\n');
  print('way                     requests  time');
  for (final (name, load) in [
    ('await inside a loop', loadOneByOne),
    ('Future.wait', loadAllAtOnce),
    ('one request (toSet)', loadInOneRequest),
  ]) {
    final api = SimulatedApi(latency);
    final run = Run();
    await load(orders, api, run);
    print('${name.padRight(24)}${'${api.requests}'.padRight(10)}${run.total!.inMilliseconds} ms');
  }
  print('\nThe fix: final ids = orders.map((o) => o.customerId).toSet().toList();'
      '\n         final customers = await api.getCustomers(ids);');
}
