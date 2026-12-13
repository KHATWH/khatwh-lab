/// Flutter Performance episode 4: a long list built all at once, or only what the screen shows.
///
/// The scenario: a products screen with 1,000 products, on a phone screen of 390 x 844
/// logical pixels (an iPhone 14) under an AppBar.
///
/// Pure Dart, no Flutter imports.
library;

const productCount = 1000;

/// The phone the tests open the screen on, in logical pixels, and its pixel ratio.
const phoneWidth = 390.0;
const phoneHeight = 844.0;
const phonePixelRatio = 3.0;

// What opening the screen builds on that phone, counted by test/flutter_performance_04_test.dart
// on Flutter 3.47. The page quotes these; the test fails if Flutter builds a different number.

/// Product tiles the phone shows at once.
const visibleTiles = 15;

/// Tiles ListView.builder builds when the screen opens: the visible ones and a few below.
const builtByBuilder = 19;

/// Every widget the list builds when the screen opens, Flutter's own included.
const widgetsInColumn = 26000;
const widgetsInBuilder = 589;

/// The most tiles alive at once while scrolling ListView.builder to the last product.
const mostAliveWhileScrolling = 24;

/// ListView.builder with shrinkWrap: true inside a Column (to put a title above it) builds every
/// tile again, and the widgets it builds: more than the plain Column, because ListView adds its own.
const widgetsInShrinkWrap = 31000;

// What opening each screen costs on a real run: tool/fp04_resources.dart on Windows in profile mode
// (AOT), Flutter 3.47, Intel i7-13650HX, 1,000 products in a 390 x 844 box. Median of 7 runs after a
// warm-up round, and the same in 4 separate launches on mains power. An earlier session measured about
// twice these times; these are the ones that repeated. buildMs is the UI thread's time for the frame that
// opens the screen; heapMB is the Dart heap after a forced GC, minus the same screen empty. A phone CPU is
// slower, so its times are longer.
const columnBuildMs = 125;
const shrinkWrapBuildMs = 150;
const builderBuildMs = 3.0;
const sliverBuildMs = 2.5;
const columnHeapMB = 47;
const shrinkWrapHeapMB = 52;

/// The builder and sliver screens add less than this to the heap, within the run-to-run noise.
const builderHeapUnderMB = 3;
