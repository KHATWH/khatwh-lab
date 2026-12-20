/// Flutter Performance episode 5: a list of 1,000 products with photos, measured on a real phone.
///
/// On a 120 Hz screen, profile mode, 2026-12-19. Each version was opened and scrolled for 4 seconds
/// at one speed, 7 times; these are the medians. The raw rounds are in tool/fp05_frames.results.jsonl and
/// tool/fp05_frames.dart runs them again. Photos are files already on the phone, so no network time.
///
/// Pure Dart, no Flutter imports.
library;

class PhoneRun {
  const PhoneRun({
    required this.version,
    required this.openUiMs,
    required this.frames,
    required this.slowFrames,
    this.photoMs,
  });

  /// The version's name in the raw results.
  final String version;

  /// The longest UI part of a frame while the list opens.
  final double openUiMs;

  /// Frames drawn during the scroll, and how many passed the screen's 8.3 ms.
  final int frames;
  final int slowFrames;

  /// From a card being built during the scroll to its photo being on it.
  final int? photoMs;
}

const columnRun = PhoneRun(version: 'Column, no photo', openUiMs: 201.9, frames: 174, slowFrames: 173);
const noPhotoRun = PhoneRun(version: 'builder, no photo', openUiMs: 10.8, frames: 482, slowFrames: 0);
const fullPhotoRun =
    PhoneRun(version: 'builder, full photo, disk', openUiMs: 11.2, frames: 484, slowFrames: 3, photoMs: 116);
const cacheWidthRun =
    PhoneRun(version: 'builder, cacheWidth, disk', openUiMs: 9.6, frames: 482, slowFrames: 0, photoMs: 24);
const thumbnailRun =
    PhoneRun(version: 'builder, thumbnail, disk', openUiMs: 10.6, frames: 482, slowFrames: 0, photoMs: 8);

/// The camera photo again, read with Image.memory: its bytes are copied on the UI thread while the list opens.
const fullPhotoMemoryRun =
    PhoneRun(version: 'builder, full photo', openUiMs: 20.7, frames: 484, slowFrames: 2, photoMs: 116);
