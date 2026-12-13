import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/flutter_performance/long_list.dart';
import 'package:khatwh_lab/flutter_performance/ep04/builder_list.dart' as builder_list;
import 'package:khatwh_lab/flutter_performance/ep04/column_list.dart' as column_list;
import 'package:khatwh_lab/flutter_performance/ep04/product.dart';
import 'package:khatwh_lab/flutter_performance/ep04/shrink_wrap_list.dart' as shrink_wrap;
import 'package:khatwh_lab/flutter_performance/ep04/sliver_list.dart' as sliver;

final _products = [for (var i = 1; i <= productCount; i++) Product('منتج $i', 10 * i)];

typedef _Screen = Widget Function(List<Product> products);

Widget _columnScreen(List<Product> p) => column_list.ProductsScreen(products: p);
Widget _builderScreen(List<Product> p) => builder_list.ProductsScreen(products: p);
Widget _shrinkWrapScreen(List<Product> p) => shrink_wrap.ProductsScreen(products: p);
Widget _sliverScreen(List<Product> p) => sliver.ProductsScreen(products: p);

void _usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(phoneWidth * phonePixelRatio, phoneHeight * phonePixelRatio);
  tester.view.devicePixelRatio = phonePixelRatio;
  addTearDown(tester.view.reset);
}

/// Opens [screen] with [products] on the phone under an AppBar, and counts what built in that
/// first frame. Flutter calls debugOnRebuildDirtyWidget for every build in debug mode.
Future<({int tiles, int widgets, int live, int visible})> _open(
  WidgetTester tester,
  _Screen screen,
  List<Product> products,
) async {
  var tiles = 0;
  var all = 0;
  widgets.debugOnRebuildDirtyWidget = (element, _) {
    all++;
    if (element.widget is ProductTile) tiles++;
  };
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(appBar: AppBar(title: const Text('المنتجات')), body: screen(products)),
  ));
  widgets.debugOnRebuildDirtyWidget = null;
  final body = tester.getRect(find.byType(screen(const []).runtimeType));
  final onScreen = find.byType(ProductTile, skipOffstage: false).evaluate().where((e) {
    final box = e.renderObject! as RenderBox;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    return rect.overlaps(body);
  }).length;
  final live = find.byType(ProductTile, skipOffstage: false).evaluate().length;
  await tester.pumpWidget(const SizedBox());
  return (tiles: tiles, widgets: all, live: live, visible: onScreen);
}

/// The widgets the list itself builds: the same screen with no products is the baseline.
Future<int> _listWidgets(WidgetTester tester, _Screen screen) async {
  final full = await _open(tester, screen, _products);
  final empty = await _open(tester, screen, const []);
  return full.widgets - empty.widgets;
}

void main() {
  testWidgets('Column in SingleChildScrollView: opening the screen builds all 1,000 tiles', (tester) async {
    _usePhone(tester);
    final r = await _open(tester, _columnScreen, _products);
    expect(r.tiles, 1000);
    expect(r.live, 1000); // and keeps all of them alive while the screen is open
    expect(r.visible, visibleTiles);
  });

  testWidgets('ListView.builder: opening the screen builds 19 tiles, the 15 on screen and a few below', (tester) async {
    _usePhone(tester);
    final r = await _open(tester, _builderScreen, _products);
    expect(r.tiles, builtByBuilder);
    expect(r.live, builtByBuilder);
    expect(r.visible, visibleTiles);
  });

  testWidgets("every widget the list builds, Flutter's own included: 26,000 vs 589", (tester) async {
    _usePhone(tester);
    expect(await _listWidgets(tester, _columnScreen), widgetsInColumn);
    expect(await _listWidgets(tester, _builderScreen), widgetsInBuilder);
  });

  testWidgets('ListView.builder while scrolling to the last product: never more than 24 alive', (tester) async {
    _usePhone(tester);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(appBar: AppBar(title: const Text('المنتجات')), body: _builderScreen(_products)),
    ));
    var most = 0;
    for (var i = 0; i < 200; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();
      final live = find.byType(ProductTile, skipOffstage: false).evaluate().length;
      if (live > most) most = live;
      if (find.text('منتج 1000').evaluate().isNotEmpty) break;
    }
    expect(find.text('منتج 1000'), findsOneWidget);
    expect(most, mostAliveWhileScrolling); // out of 1,000, scrolling 400 pixels at a time
    await tester.pumpWidget(const SizedBox());
  });


  testWidgets('ListView(children:) builds 19 too, but shrinkWrap inside a Column builds all 1,000', (tester) async {
    _usePhone(tester);
    final children = await _open(tester, (p) => ListView(children: [for (final x in p) ProductTile(product: x)]), _products);
    expect(children.tiles, builtByBuilder);
    final shrinkWrap = await _open(
      tester,
      (p) => SingleChildScrollView(
        child: Column(children: [
          const Text('العروض'),
          ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [for (final x in p) ProductTile(product: x)],
          ),
        ]),
      ),
      _products,
    );
    expect(shrinkWrap.tiles, productCount);
  });

  testWidgets('both screens show the same first product', (tester) async {
    _usePhone(tester);
    for (final screen in [_columnScreen, _builderScreen]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen(_products))));
      expect(find.text('منتج 1'), findsOneWidget);
      expect(find.text('10 جنيه'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('ListView.builder with shrinkWrap under a title builds all 1,000 again', (tester) async {
    _usePhone(tester);
    final r = await _open(tester, _shrinkWrapScreen, _products);
    expect(r.tiles, productCount);
    expect(r.live, productCount);
    expect(await _listWidgets(tester, _shrinkWrapScreen), widgetsInShrinkWrap);
  });

  testWidgets('CustomScrollView with the title and SliverList.builder builds 19, like ListView.builder', (tester) async {
    _usePhone(tester);
    final r = await _open(tester, _sliverScreen, _products);
    expect(r.tiles, builtByBuilder);
    expect(r.live, builtByBuilder);
    expect(await _listWidgets(tester, _sliverScreen), widgetsInBuilder);
  });
}
