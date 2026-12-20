// Flutter Performance episode 5: opens the products list in each version and scrolls it at one speed,
// and prints the frame times DevTools draws. Run it on a real phone, in profile mode:
//
//   flutter run --profile -t tool/fp05_frames.dart
//
// Every product gets its own photo as far as Flutter knows (a separate ImageProvider key), from one
// 12 MP camera file, so the image cache cannot hand the same decoded photo to all the cards.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

const products = 1000;
const rounds = int.fromEnvironment('rounds', defaultValue: 7);
const only = String.fromEnvironment('only');

/// Opens the list and stops there, so a CPU profile holds nothing but opening.
const openOnly = bool.fromEnvironment('openOnly');
const scrollFor = Duration(seconds: 4);
const pixelsPerSecond = 2500.0;

enum Photo { none, full, cacheWidth, thumbnail }

class Version {
  const Version(this.name, {required this.column, required this.photo, this.fromDisk = false});
  final String name;
  final bool column;
  final Photo photo;

  /// Where a photo the app has already downloaded comes from. Without it the bytes sit in Dart's memory.
  final bool fromDisk;
}

const versions = [
  Version('builder, no photo', column: false, photo: Photo.none),
  Version('builder, full photo', column: false, photo: Photo.full),
  Version('builder, cacheWidth', column: false, photo: Photo.cacheWidth),
  Version('builder, thumbnail', column: false, photo: Photo.thumbnail),
  Version('builder, full photo, disk', column: false, photo: Photo.full, fromDisk: true),
  Version('builder, cacheWidth, disk', column: false, photo: Photo.cacheWidth, fromDisk: true),
  Version('builder, thumbnail, disk', column: false, photo: Photo.thumbnail, fromDisk: true),
  Version('Column, no photo', column: true, photo: Photo.none),
  Version('Column, thumbnail', column: true, photo: Photo.thumbnail),
];

/// An accessibility service on the phone (a screen reader, Phone Link) makes Flutter build a second tree,
/// for that service, in every frame. Off unless asked for, so the numbers are the list's own.
const semantics = bool.fromEnvironment('semantics');

class _Binding extends WidgetsFlutterBinding {
  @override
  bool get semanticsEnabled => semantics && super.semanticsEnabled;
}

late final ByteData camera, small;
late final File cameraFile, smallFile;
final shown = ValueNotifier<Version?>(null);
final scroll = ScrollController();
final frames = <FrameTiming>[];

/// Milliseconds from a card being built to its photo being on it, and the cards that left the screen
/// before their photo came: the frame chart shows neither.
final photoMs = <int>[];
var leftWithoutPhoto = 0;

Future<void> main() async {
  _Binding();
  camera = await rootBundle.load('assets/camera-photo.jpg');
  small = await rootBundle.load('assets/camera-photo-480.jpg');
  final folder = Directory.systemTemp.path;
  cameraFile = File('$folder/camera.jpg')..writeAsBytesSync(Uint8List.sublistView(camera));
  smallFile = File('$folder/small.jpg')..writeAsBytesSync(Uint8List.sublistView(small));
  SchedulerBinding.instance.addTimingsCallback(frames.addAll);
  runApp(
    MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: ValueListenableBuilder(
            valueListenable: shown,
            builder: (_, v, _) => v == null ? const SizedBox.expand() : _List(v),
          ),
        ),
      ),
    ),
  );
  await Future<void>.delayed(const Duration(seconds: 3));
  final hz = WidgetsBinding.instance.platformDispatcher.views.first.display.refreshRate;
  debugPrint('FP05 ${jsonEncode({'hz': hz})}');
  // Round 0 warms up and is marked, so the summary can leave it out.
  for (var r = 0; r <= rounds; r++) {
    for (final v in versions.where((v) => only.isEmpty || v.name == only)) {
      await _measure(v, r, hz);
    }
  }
  debugPrint('FP05 done');
}

Future<void> _measure(Version v, int round, double hz) async {
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
  await Future<void>.delayed(const Duration(milliseconds: 1500));
  frames.clear();
  shown.value = v;
  await Future<void>.delayed(const Duration(milliseconds: 5000));
  final open = _read(hz);
  leftWithoutPhoto = 0; // scrolling only
  if (openOnly) {
    debugPrint('FP05 ${jsonEncode({'v': v.name, 'r': round, 'open': open})}');
    shown.value = null;
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return;
  }
  scroll.animateTo(pixelsPerSecond * scrollFor.inSeconds, duration: scrollFor, curve: Curves.linear);
  var peak = 0;
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(scrollFor ~/ 20);
    peak = math.max(peak, ProcessInfo.currentRss);
  }
  await Future<void>.delayed(const Duration(milliseconds: 500));
  final moving = _read(hz);
  debugPrint(
    'FP05 ${jsonEncode({'v': v.name, 'r': round, 'open': open, 'scroll': moving, 'rssMB': peak >> 20})}',
  );
  shown.value = null;
  await Future<void>.delayed(const Duration(milliseconds: 500));
}

Map<String, Object> _read(double hz) {
  final budget = 1000 / hz;
  final ui = [for (final f in frames) f.buildDuration.inMicroseconds / 1000]..sort();
  final raster = [for (final f in frames) f.rasterDuration.inMicroseconds / 1000]..sort();
  final slow = frames.where(
    (f) => f.buildDuration.inMicroseconds / 1000 > budget || f.rasterDuration.inMicroseconds / 1000 > budget,
  );
  double at(List<num> l, double p) => l.isEmpty ? 0 : (l[((l.length - 1) * p).round()] * 10).round() / 10;
  final out = {
    'n': frames.length,
    'slow': slow.length,
    'ui50': at(ui, .5),
    'ui99': at(ui, .99),
    'uiMax': at(ui, 1),
    'photo50': at(photoMs..sort(), .5),
    'photo99': at(photoMs, .99),
    'photos': photoMs.length,
    'noPhoto': leftWithoutPhoto,
    'ra50': at(raster, .5),
    'ra99': at(raster, .99),
    'raMax': at(raster, 1),
  };
  frames.clear();
  photoMs.clear();
  return out;
}

class _List extends StatelessWidget {
  const _List(this.version);
  final Version version;

  @override
  Widget build(BuildContext context) => version.column
      ? SingleChildScrollView(
          controller: scroll,
          child: Column(children: [for (var i = 0; i < products; i++) _Card(i, version)]),
        )
      : ListView.builder(controller: scroll, itemCount: products, itemBuilder: (_, i) => _Card(i, version));
}

class _Card extends StatefulWidget {
  const _Card(this.i, this.version);
  final int i;
  final Version version;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  final _waiting = Stopwatch()..start();

  @override
  void dispose() {
    if (widget.version.photo != Photo.none && _waiting.isRunning) leftWithoutPhoto++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const w = 160.0, h = 120.0;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    Widget picture(ByteData bytes, File file, {int? cacheWidth}) {
      // Every product needs its own cache key: a new view over the same bytes, or the same file at a
      // scale that differs by a hair (the drawn size is fixed below, so the scale changes nothing else).
      final ImageProvider photo = widget.version.fromDisk
          ? FileImage(file, scale: 1 + widget.i / 1000000)
          : MemoryImage(Uint8List.sublistView(bytes));
      return Image(
        image: ResizeImage.resizeIfNeeded(cacheWidth, null, photo),
        width: w,
        height: h,
        fit: BoxFit.cover,
        frameBuilder: (_, child, frame, _) {
          if (frame != null && _waiting.isRunning) {
            _waiting.stop();
            photoMs.add(_waiting.elapsedMilliseconds);
          }
          return child;
        },
      );
    }

    return Card(
      child: Row(
        children: [
          switch (widget.version.photo) {
            Photo.none => const SizedBox(width: w, height: h),
            Photo.full => picture(camera, cameraFile),
            Photo.cacheWidth => picture(camera, cameraFile, cacheWidth: (w * dpr).round()),
            Photo.thumbnail => picture(small, smallFile),
          },
          const SizedBox(width: 16),
          Column(children: [Text('منتج ${widget.i + 1}'), Text('${(widget.i + 1) * 10} جنيه')]),
        ],
      ),
    );
  }
}
