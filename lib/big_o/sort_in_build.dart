/// Big O episode 3: a sort inside `build` runs again on every rebuild.
///
/// The scenario: a page of n products shown by price. The header fades as you scroll,
/// so every scroll frame calls setState, and every build sorts all n products again.
///
/// Pure Dart, no Flutter imports.
library;

import 'dart:math';

class PricedItem {
  const PricedItem(this.id, this.price);

  final int id;
  final int price;
}

/// n products with prices from 1 to 10,000, shuffled the same way every time (fixed seed).
List<PricedItem> makeItems(int n, {int seed = 3}) {
  final rnd = Random(seed);
  return [for (var i = 0; i < n; i++) PricedItem(i, 1 + rnd.nextInt(10000))];
}

/// Sorts a copy by price, the way the build does, and counts every comparison.
({List<PricedItem> sorted, int comparisons}) sortByPrice(List<PricedItem> items) {
  var comparisons = 0;
  final sorted = [...items]
    ..sort((a, b) {
      comparisons++;
      return a.price.compareTo(b.price);
    });
  return (sorted: sorted, comparisons: comparisons);
}

/// Comparisons Dart makes on Android/iOS sorting `makeItems(5000)` by price.
/// The tests check it; a browser's sort makes a different number.
const phoneComparisons5000 = 74026;

/// One second of scrolling at 60 frames a second.
const framesPerSecond = 60;

/// How long one sort of [items] takes, in milliseconds.
double sortMs(List<PricedItem> items) {
  final sw = Stopwatch()..start();
  final sorted = [...items]..sort((a, b) => a.price.compareTo(b.price));
  sw.stop();
  if (sorted.length != items.length) throw StateError('unreachable');
  return sw.elapsedMicroseconds / 1000;
}
