/// Clean Code episode 4 (chapter 4, Comments): the checkout from chapter 3, once with a comment on
/// every function and once with one comment. The business asks for the same 4 changes as chapter 3,
/// one after another; the code changes, the comments don't. Which comments are still true?
///
/// A comment's claim is checked by running the code it sits on, never by reading [StoreRules].
/// Pure Dart, no Flutter imports.
library;

import 'store.dart';
import 'with_comments.dart' as commented;
import 'without_comments.dart' as plain;

/// What a comment is: one that says something the code can check, or one that only repeats the code.
enum CommentKind { claim, repeatsCode }

/// One comment, word for word as it appears in its example file, and how to check it against the code.
class CodeComment {
  const CodeComment(this.text, this.holds, {this.kind = CommentKind.claim});

  final String text;
  final CommentKind kind;

  /// Runs the code under [rules] and says whether the comment still describes it.
  final bool Function(StoreRules rules) holds;

  bool liesUnder(StoreRules rules) => kind == CommentKind.claim && !holds(rules);
}

Order _order(double subtotal, String? coupon, [String city = 'cairo']) =>
    Order([CartItem(subtotal, 1)], city, coupon: coupon);

bool _same(double a, double b) => (a - b).abs() < 1e-9;

/// The 5 comments in lib/clean_code/ch04/with_comments.dart.
final withComments = <CodeComment>[
  CodeComment('// بيحسب إجمالي الطلب', (_) => true, kind: CommentKind.repeatsCode),
  CodeComment('// SAVE10: خصم 10%',
      (r) => _same(commented.Checkout(r).discountAmount(_order(1000, 'SAVE10')), 100)),
  CodeComment('// SAVE20: خصم 20% للطلبات فوق 500 جنيه', (r) {
    final c = commented.Checkout(r);
    return _same(c.discountAmount(_order(500, 'SAVE20')), 0) &&
        _same(c.discountAmount(_order(501, 'SAVE20')), 501 * 20 / 100);
  }),
  CodeComment('// القاهرة والجيزة 30 جنيه، وباقي المحافظات 60', (r) {
    final c = commented.Checkout(r);
    return _same(c.shippingFee('cairo'), 30) && _same(c.shippingFee('giza'), 30) && _same(c.shippingFee('alex'), 60);
  }),
  CodeComment('// ضريبة 14%', (r) => _same(commented.Checkout(r).withVat(100), 114)),
];

/// The 1 comment in lib/clean_code/ch04/without_comments.dart: why `>` and not `>=`.
final withoutComments = <CodeComment>[
  CodeComment('// أكبر من الحد بس، مش يساويه: الطلب اللي على الحد بالظبط مالوش خصم', (r) {
    final c = plain.Checkout(r);
    final limit = r.save20Minimum;
    return _same(c.discountAmount(_order(limit, 'SAVE20')), 0) && c.discountAmount(_order(limit + 1, 'SAVE20')) > 0;
  }),
];

/// The store after each request from the business: chapter 3's 4 changes, applied one after another.
typedef Step = ({String label, StoreRules rules});

const steps = <Step>[
  (label: 'النهارده', rules: StoreRules()),
  (label: 'الضريبة بقت 15%', rules: StoreRules(vatRate: 0.15)),
  (label: 'شحن المحافظات البعيدة بقى 70 جنيه', rules: StoreRules(vatRate: 0.15, farShipping: 70)),
  (label: 'SAVE20 بقى للطلبات فوق 1,000 جنيه', rules: StoreRules(vatRate: 0.15, farShipping: 70, save20Minimum: 1000)),
  (
    label: 'SAVE10 بقى 15%',
    rules: StoreRules(vatRate: 0.15, farShipping: 70, save20Minimum: 1000, save10Percent: 15),
  ),
];

/// The comments in [comments] that no longer describe the code under [rules].
List<CodeComment> lying(List<CodeComment> comments, StoreRules rules) => [
      for (final c in comments)
        if (c.liesUnder(rules)) c,
    ];

/// One order to price two ways: a customer in Alexandria, 999 EGP, coupon SAVE20.
final sampleOrder = _order(999, 'SAVE20', 'alex');

/// The total for [sampleOrder] if you price it from what the comments say (the rules they describe).
double totalByComments() => commented.Checkout(const StoreRules()).orderTotal(sampleOrder);

/// The total the code actually charges for [sampleOrder] under [rules].
double totalByCode(StoreRules rules) => commented.Checkout(rules).orderTotal(sampleOrder);

/// Money as the page and post print it: 2 decimals, thousands separated.
String money(double v) {
  final s = v.toStringAsFixed(2);
  final parts = s.split('.');
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '$whole.${parts[1]}';
}
