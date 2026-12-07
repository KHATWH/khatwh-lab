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
