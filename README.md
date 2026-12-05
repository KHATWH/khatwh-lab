# مختبر خطوة · Khatwh Lab

الكود اللي ورا كل بوست في سلاسل خطوة التقنية على لينكدإن. شغّله على جهازك، قيسه، وخده في مشروعك.
التجربة التفاعلية بالأنيميشن على **[khatwh.com/lab](https://khatwh.com/lab/)**.

The code behind each post in Khatwh's LinkedIn tech series. Pure Dart: run it, measure it, reuse it.

## السلاسل · Series

| السلسلة | التجربة | الحلقات |
|---|---|---|
| Big O في Flutter | [khatwh.com/lab/big-o](https://khatwh.com/lab/big-o) | 1 من 5 |
| Clean Code في Dart | [khatwh.com/lab/clean-code](https://khatwh.com/lab/clean-code) | قريب |
| أداء Flutter | [khatwh.com/lab/flutter-performance](https://khatwh.com/lab/flutter-performance) | قريب |

## Big O 1: الـ contains اللي جوه loop

**التجربة:** [khatwh.com/lab/big-o/1](https://khatwh.com/lab/big-o/1)

عندك متجر فيه 10,000 منتج، واليوزر عامل 200 منتج favorite. أول ما يفتح الأبلكيشن، عايز تحط
قلب على المنتجات اللي في المفضلة بتاعته. السطر ده بيعمل كده، وشغال من غير ولا error:

```dart
final favorites = products.where((p) => favoriteIds.contains(p.id)).toList();
```

بس `favoriteIds` هنا List، والـ `contains` بتقراها من أولها مع كل منتج. النتيجة 1,980,100 مقارنة
كل مرة الشاشة تتفتح. الحل سطر واحد قبل الـ loop:

```dart
final favSet = favoriteIds.toSet();
final favorites = products.where((p) => favSet.contains(p.id)).toList();
```

والمقارنات بتنزل لـ 10,200.

```bash
dart run bin/big_o_01_contains.dart
```

بتطبع عدد المقارنات والوقت للنسختين مع 1,000 و5,000 و10,000 و20,000 منتج، وبتتأكد إن الاتنين
لقوا نفس المنتجات. الأوقات بتفرق من جهاز للتاني، وعدد المقارنات ثابت.

| الملف | فيه إيه |
|---|---|
| [`lib/big_o/contains.dart`](lib/big_o/contains.dart) | النسختين، وحسبة عدد المقارنات، والقياس |
| [`test/big_o_01_contains_test.dart`](test/big_o_01_contains_test.dart) | بيتأكد إن النسختين بيطلعوا نفس النتيجة، وإن كل رقم في البوست طالع من الحساب |
| [`bin/big_o_01_contains.dart`](bin/big_o_01_contains.dart) | القياس في الترمينال |

## تشغيل · Run

محتاج Dart 3.13 أو أحدث (أو Flutter، لأنه جواه Dart). مش محتاج Flutter نفسه.

```bash
dart pub get
dart test                             # النسختين بيطلعوا نفس النتيجة، والأرقام مظبوطة
dart run bin/big_o_01_contains.dart   # القياس على جهازك
```

كل حلقة جديدة بتنزل هنا بنفس الشكل: ملف في `lib/<series>/`، وtest، وأمر في `bin/`.

---

[Khatwh](https://khatwh.com) · عمله محمد عبد اللطيف · MIT License
