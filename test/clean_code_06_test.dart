import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khatwh_lab/clean_code/edited_parts.dart';
import 'package:khatwh_lab/clean_code/ch06/data.dart' as data;
import 'package:khatwh_lab/clean_code/ch06/data_new_method.dart' as data_method;
import 'package:khatwh_lab/clean_code/ch06/data_new_question.dart' as data_question;
import 'package:khatwh_lab/clean_code/ch06/objects.dart' as objects;
import 'package:khatwh_lab/clean_code/ch06/objects_new_method.dart' as objects_method;
import 'package:khatwh_lab/clean_code/ch06/objects_new_question.dart' as objects_question;

const _dir = 'lib/clean_code/ch06';
String _read(String name) => File('$_dir/$name.dart').readAsStringSync();

void main() {
  test('both designs give the same answers for every payment method', () {
    const pairs = [
      (data.Cash(), objects.Cash()),
      (data.Card(), objects.Card()),
      (data.Wallet(), objects.Wallet()),
    ];
    for (final (data.Payment d, objects.Payment o) in pairs) {
      for (final amount in [100.0, 499.0, 1000.0]) {
        expect(data.feeOf(d, amount), o.fee(amount));
      }
      expect(data.labelOf(d), o.label);
      expect(data.refundDaysOf(d), o.refundDays);
    }
  });

  test('both designs still agree after each change', () {
    expect(data_method.feeOf(const data_method.Installments(), 1000), 60);
    expect(const objects_method.Installments().fee(1000), 60);
    expect(data_method.labelOf(const data_method.Installments()), const objects_method.Installments().label);
    expect(data_method.refundDaysOf(const data_method.Installments()), const objects_method.Installments().refundDays);

    expect(data_question.isPaidNow(const data_question.Cash()), const objects_question.Cash().isPaidNow);
    expect(data_question.isPaidNow(const data_question.Card()), const objects_question.Card().isPaidNow);
    expect(data_question.isPaidNow(const data_question.Wallet()), const objects_question.Wallet().isPaidNow);
  });

  test('a new payment method: 3 functions edited in the data design, nothing edited in the objects design', () {
    expect(partsTouched(_read('data'), _read('data_new_method')), (edited: 3, added: 1));
    expect(partsTouched(_read('objects'), _read('objects_new_method')), (edited: 0, added: 1));
  });

  test('a new question: nothing edited in the data design, the interface and all 3 classes in the objects design', () {
    expect(partsTouched(_read('data'), _read('data_new_question')), (edited: 0, added: 1));
    expect(partsTouched(_read('objects'), _read('objects_new_question')), (edited: 4, added: 0));
  });

  test('sealed: adding the class alone does not compile, and the analyzer points at the 3 switches', () async {
    final tmp = File('$_dir/tmp_only_the_class.dart')
      ..writeAsStringSync('${_read('data')}\nclass Installments extends Payment {\n  const Installments();\n}\n');
    addTearDown(() => tmp.deleteSync());
    final r = await Process.run('dart', ['analyze', tmp.path], runInShell: true);
    expect(r.exitCode, isNot(0));
    expect('non_exhaustive_switch_expression'.allMatches('${r.stdout}').length, 3);
  });

  test('every example file is dart-format clean, so the parts are comparable', () async {
    final r = await Process.run('dart', ['format', '--output=none', '--set-exit-if-changed', _dir], runInShell: true);
    expect(r.exitCode, 0, reason: '${r.stdout}');
  });
}
