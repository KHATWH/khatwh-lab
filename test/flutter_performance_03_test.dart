import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' as painting;
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/flutter_performance/decode_size.dart';
import 'package:khatwh_lab/flutter_performance/ep03/product.dart';
import 'package:khatwh_lab/flutter_performance/ep03/with_cache_width.dart' as with_cw;
import 'package:khatwh_lab/flutter_performance/ep03/without_cache_width.dart' as without_cw;

/// The camera photo the page uses: a real 4000 x 3000 JPEG.
final _photo = File('assets/camera-photo.jpg').readAsBytesSync();

Product _product(int i) => Product('منتج $i', 100 * i, 'https://shop.test/photos/$i.jpg');

/// Shows [card] on a phone with 3 physical pixels per logical one, lets Image.network download
/// and decode the photo for real, and returns the size of the image it decoded.
Future<ui.Image> _decoded(WidgetTester tester, Widget card) async {
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: card))));
  final provider = tester.widget<Image>(find.byType(Image)).image;
  await tester.runAsync(() => precacheImage(provider, tester.element(find.byType(Image))));
  await tester.pump();
  return tester.widget<RawImage>(find.byType(RawImage)).image!;
}

void main() {
  test('the asset is a 4000 x 3000 camera photo', () async {
    final codec = await ui.instantiateImageCodec(_photo);
    final frame = await codec.getNextFrame();
    expect(frame.image.width, photoWidth);
    expect(frame.image.height, photoHeight);
  });

  _photoTest('without cacheWidth: the 160 x 120 box holds a 4000 x 3000 image, 45.8 MB', (tester) async {
    final image = await _decoded(tester, without_cw.ProductCard(product: _product(1)));
    expect(image.width, 4000);
    expect(image.height, 3000);
    expect(decodedBytes(image.width, image.height), 48000000);
    expect(inMb(48000000), '45.8');
    expect(imageCache.currentSizeBytes, 48000000);
  });

  _photoTest('with cacheWidth on a 3x screen: 480 x 360, 0.66 MB', (tester) async {
    final image = await _decoded(tester, with_cw.ProductCard(product: _product(1)));
    expect(cacheWidthFor(cardPhotoWidth, 3), 480);
    expect(image.width, 480);
    expect(image.height, heightForWidth(480));
    expect(image.height, 360);
    expect(decodedBytes(image.width, image.height), 691200);
    expect(inMb(691200, digits: 2), '0.66');
    expect(imageCache.currentSizeBytes, 691200);
  });

  test('the numbers the page and the post quote', () {
    final full = decodedBytes(photoWidth, photoHeight);
    final small = decodedBytes(480, 360);
    expect(full ~/ small, 69); // 69 times less memory per photo
    expect(inMb(6 * full), '274.7'); // a screen of 6 cards
    expect(inMb(6 * small, digits: 2), '3.96');
    expect(imageCacheBytes, 100 * mb);
    expect(fitInCache(full), 2); // the default cache keeps 2 camera photos
    expect(fitInCache(small), 151);
  });

  _photoTest("Flutter's ImageCache keeps 100 MB by default: only 2 full-size photos", (tester) async {
    expect(imageCache.maximumSizeBytes, imageCacheBytes);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Builder(builder: (context) => const SizedBox())),
    ));
    final context = tester.element(find.byType(SizedBox));
    await tester.runAsync(() async {
      for (var i = 1; i <= 3; i++) {
        await precacheImage(NetworkImage(_product(i).photoUrl), context);
      }
    });
    // The third photo pushed the first one out: scroll back and it downloads and decodes again.
    expect(imageCache.currentSize, 2);
    expect(imageCache.containsKey(NetworkImage(_product(1).photoUrl)), isFalse);
    expect(imageCache.containsKey(NetworkImage(_product(3).photoUrl)), isTrue);
  });

}

/// Answers every request with the photo, the way the seller's image host would.
class _PhotoServer extends Fake implements HttpClient {
  _PhotoServer(this.bytes);

  final List<int> bytes;

  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _Request(bytes);
}

class _Request extends Fake implements HttpClientRequest {
  _Request(this.bytes);

  final List<int> bytes;

  @override
  final HttpHeaders headers = _Headers();

  @override
  Future<HttpClientResponse> close() async => _Response(bytes);
}

class _Headers extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _Response extends Stream<List<int>> with Fake implements HttpClientResponse {
  _Response(this.bytes);

  final List<int> bytes;

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) =>
      Stream<List<int>>.value(bytes).listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
}

/// A widget test whose Image.network downloads get [_photo] from [_PhotoServer]. Flutter checks
/// that the hook is unset before tearDown runs, so it is unset at the end of the body.
void _photoTest(String description, Future<void> Function(WidgetTester tester) body) {
  testWidgets(description, (tester) async {
    painting.debugNetworkImageHttpClientProvider = () => _PhotoServer(_photo);
    imageCache.clear();
    try {
      await body(tester);
    } finally {
      painting.debugNetworkImageHttpClientProvider = null;
      imageCache.clear();
    }
  });
}
