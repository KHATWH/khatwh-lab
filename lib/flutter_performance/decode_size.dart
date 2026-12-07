/// Flutter Performance episode 3: an image takes memory for the size it is decoded at,
/// not the size it is shown at.
///
/// The scenario: a grid of product cards. Each card shows the seller's photo in a
/// 160 x 120 box, and the photo came straight from a phone camera: 4000 x 3000 pixels.
///
/// Pure Dart, no Flutter imports.
library;

/// A 12 MP phone camera photo, the size of assets/camera-photo.jpg.
const photoWidth = 4000;
const photoHeight = 3000;

/// The photo box on each product card, in logical pixels.
const cardPhotoWidth = 160;
const cardPhotoHeight = 120;

/// A decoded image keeps 4 bytes a pixel in memory (RGBA), whatever the file's size on disk.
const bytesPerPixel = 4;

/// Flutter's ImageCache keeps at most this many bytes of decoded images by default (100 MiB).
const imageCacheBytes = 100 << 20;

/// One megabyte, as the page counts it: 1,048,576 bytes, the same unit as the cache's 100.
const mb = 1 << 20;

int decodedBytes(int width, int height) => width * height * bytesPerPixel;

/// The pixels the box needs on a screen with [devicePixelRatio] physical pixels per logical one.
int cacheWidthFor(int logicalWidth, double devicePixelRatio) => (logicalWidth * devicePixelRatio).round();

/// The height Flutter decodes to when only cacheWidth is given: the photo keeps its shape.
int heightForWidth(int width) => (width * photoHeight / photoWidth).round();

/// How many decoded images of [bytes] each the default ImageCache can keep.
int fitInCache(int bytes) => imageCacheBytes ~/ bytes;

/// 45.8 for 48,000,000 bytes.
String inMb(int bytes, {int digits = 1}) => (bytes / mb).toStringAsFixed(digits);
