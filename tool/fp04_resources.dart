// Measures what opening each Flutter Performance 4 screen costs: UI-thread build time and Dart heap.
// Run it on a real build, not in a test: add a desktop platform once (flutter create --platforms=windows .),
// then flutter run -d windows --profile -t tool/fp04_resources.dart. It prints one RESULT line per screen.
import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:isolate' as iso;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';

import 'package:khatwh_lab/flutter_performance/ep04/builder_list.dart' as builder_list;
import 'package:khatwh_lab/flutter_performance/ep04/column_list.dart' as column_list;
import 'package:khatwh_lab/flutter_performance/ep04/product.dart';
import 'package:khatwh_lab/flutter_performance/ep04/shrink_wrap_list.dart' as shrink_wrap;
import 'package:khatwh_lab/flutter_performance/ep04/sliver_list.dart' as sliver;

final products = [for (var i = 1; i <= 1000; i++) Product('منتج $i', 10 * i)];

final variants = <String, Widget Function()>{
  'column': () => column_list.ProductsScreen(products: products),
  'builder': () => builder_list.ProductsScreen(products: products),
  'shrinkWrap': () => shrink_wrap.ProductsScreen(products: products),
  'sliver': () => sliver.ProductsScreen(products: products),
};

final host = GlobalKey<_HostState>();

void main() {
  runApp(Center(
    child: SizedBox(
      width: 390,
      height: 844,
      child: MaterialApp(home: Host(key: host)),
    ),
  ));
  WidgetsBinding.instance.addPostFrameCallback((_) => _run());
}

class Host extends StatefulWidget {
  const Host({super.key});
  @override
  State<Host> createState() => _HostState();
}

class _HostState extends State<Host> {
  Widget Function()? screen;
  void show(Widget Function()? s) => setState(() => screen = s);
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('المنتجات')),
        body: screen?.call() ?? const SizedBox(),
      );
}

late VmService vm;
late String isolateId;

Future<int> heapAfterGc() async {
  await vm.getAllocationProfile(isolateId, gc: true);
  final u = await vm.getMemoryUsage(isolateId);
  return u.heapUsage!;
}

Future<void> settle() => Future.delayed(const Duration(milliseconds: 600));

Future<Map<String, num>> measure(Widget Function() s) async {
  host.currentState!.show(null);
  await settle();
  final heap0 = await heapAfterGc();
  final rss0 = ProcessInfo.currentRss;

  final timings = <FrameTiming>[];
  void onTimings(List<FrameTiming> t) => timings.addAll(t);
  SchedulerBinding.instance.addTimingsCallback(onTimings);

  final sw = Stopwatch()..start();
  final done = Completer<void>();
  host.currentState!.show(s);
  SchedulerBinding.instance.addPostFrameCallback((_) {
    sw.stop();
    done.complete();
  });
  await done.future;
  await settle();
  SchedulerBinding.instance.removeTimingsCallback(onTimings);

  final heap1 = await heapAfterGc();
  final rss1 = ProcessInfo.currentRss;
  final first = timings.isEmpty ? null : timings.first;
  return {
    'uiMs': sw.elapsedMicroseconds / 1000,
    'buildMs': (first?.buildDuration.inMicroseconds ?? -1000) / 1000,
    'rasterMs': (first?.rasterDuration.inMicroseconds ?? -1000) / 1000,
    'heapKB': (heap1 - heap0) / 1024,
    'rssKB': (rss1 - rss0) / 1024,
  };
}

Future<void> _run() async {
  await developer.Service.controlWebServer(enable: true);
  final info = await developer.Service.getInfo();
  vm = await vmServiceConnectUri(info.serverWebSocketUri!.toString());
  isolateId = developer.Service.getIsolateId(iso.Isolate.current)!;
  await settle();

  // Warm-up round, thrown away: fonts, text shaping and shader caches load on first use.
  for (final s in variants.values) {
    await measure(s);
  }

  const reps = 7;
  final results = {for (final k in variants.keys) k: <Map<String, num>>[]};
  for (var r = 0; r < reps; r++) {
    final keys = variants.keys.toList();
    final order = [...keys.skip(r % keys.length), ...keys.take(r % keys.length)];
    for (final k in order) {
      results[k]!.add(await measure(variants[k]!));
    }
  }

  num median(List<num> xs) {
    final s = [...xs]..sort();
    return s[s.length ~/ 2];
  }

  for (final k in variants.keys) {
    final rs = results[k]!;
    final line = [
      for (final m in rs.first.keys) '$m=${median([for (final x in rs) x[m]!]).toStringAsFixed(1)}',
    ].join(' ');
    // ignore: avoid_print
    print('RESULT $k $line');
  }
  // ignore: avoid_print
  print('RAW $results');
  await vm.dispose();
  exit(0);
}
