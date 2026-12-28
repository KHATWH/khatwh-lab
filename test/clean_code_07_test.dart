import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/clean_code/ch07/api.dart';
import 'package:khatwh_lab/clean_code/ch07/swallowed.dart' as swallowed;
import 'package:khatwh_lab/clean_code/ch07/translated.dart' as translated;

void main() {
  test('catch (e) { return []; }: 5 situations, one text, and nothing reported', () async {
    final texts = {for (final s in Situation.values) await swallowed.screenText(FakeApi(s))};
    expect(texts, {'ماعندكش طلبات لسه'});
  });

  test('translated: 4 situations, 4 texts', () async {
    final expected = Situation.values.where((s) => s != Situation.fieldRenamed);
    final texts = {for (final s in expected) await translated.screenText(FakeApi(s))};
    expect(texts, hasLength(4));
  });

  test('the renamed field is a bug: it is not caught, so crash reporting can see it', () {
    expect(translated.screenText(const FakeApi(Situation.fieldRenamed)), throwsA(isA<TypeError>()));
  });
}
