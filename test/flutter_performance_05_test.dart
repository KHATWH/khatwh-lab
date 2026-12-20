import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/flutter_performance/ep05/frame_watch.dart';
import 'package:khatwh_lab/flutter_performance/photo_list_phone.dart';

/// A frame whose UI part took [uiMs] and raster part [rasterMs], as the engine reports it.
FrameTiming _frame(double uiMs, double rasterMs) {
  final ui = (uiMs * 1000).round();
  final raster = (rasterMs * 1000).round();
  return FrameTiming(
    vsyncStart: 0,
    buildStart: 0,
    buildFinish: ui,
    rasterStart: ui,
    rasterFinish: ui + raster,
    rasterFinishWallTime: ui + raster,
  );
}

/// Hands [frames] to every addTimingsCallback, the way the engine does after drawing them.
void _report(WidgetTester tester, List<FrameTiming> frames) =>
    tester.binding.platformDispatcher.onReportTimings!(frames);

void main() {
  test('a frame has 1000 / 60 = 16.7 ms, and 8.3 ms on a 120 Hz screen', () {
    expect(frameBudget(60).inMicroseconds, 16667);
    expect(frameBudget(120).inMicroseconds, 8333);
  });

  test('the phone numbers on the page are the medians of the 7 measured rounds', () {
    final rounds = File('tool/fp05_frames.results.jsonl')
        .readAsLinesSync()
        .map((l) => jsonDecode(l) as Map<String, dynamic>)
        .where((r) => r['v'] != null && r['r'] != 0); // round 0 is the warm-up
    for (final run in [columnRun, noPhotoRun, fullPhotoRun, cacheWidthRun, thumbnailRun, fullPhotoMemoryRun]) {
      num median(String part, String key) {
        final all = [for (final r in rounds) if (r['v'] == run.version) (r[part] as Map)[key] as num]..sort();
        expect(all, hasLength(7), reason: run.version);
        return all[3];
      }

      expect(run.openUiMs, median('open', 'uiMax'), reason: run.version);
      expect(run.frames, median('scroll', 'n'), reason: run.version);
      expect(run.slowFrames, median('scroll', 'slow'), reason: run.version);
      expect(run.photoMs ?? 0, median('scroll', 'photo50'), reason: run.version);
    }
  });

  testWidgets('the example prints only the frames that pass the budget', (tester) async {
    final printed = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
    try {
      tester.view.display.refreshRate = 60;
      addTearDown(tester.view.display.reset);
      watchFrames();
      _report(tester, [_frame(40, 2), _frame(5, 4), _frame(3, 20)]);
    } finally {
      debugPrint = original; // the binding checks it is back before the test ends
    }
    expect(printed, ['frame بطيء: UI 40ms، Raster 2ms', 'frame بطيء: UI 3ms، Raster 20ms']);
  });
}
