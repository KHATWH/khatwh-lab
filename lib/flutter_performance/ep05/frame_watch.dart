import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// الوقت المتاح لكل frame، حسب سرعة الشاشة.
Duration frameBudget(double refreshRate) => Duration(microseconds: (1000000 / refreshRate).round());

/// نفس الأرقام اللي DevTools بيرسمها، بس جوه الأبلكيشن.
void watchFrames() {
  final screen = PlatformDispatcher.instance.displays.first;
  SchedulerBinding.instance.addTimingsCallback((List<FrameTiming> frames) {
    final budget = frameBudget(screen.refreshRate);
    for (final f in frames) {
      final ui = f.buildDuration; // الـ build والـ layout بتوع الكود بتاعك
      final raster = f.rasterDuration; // رسم الـ frame على الشاشة
      if (ui > budget || raster > budget) {
        debugPrint('frame بطيء: UI ${ui.inMilliseconds}ms، Raster ${raster.inMilliseconds}ms');
      }
    }
  });
}
