# مختبر خطوة · Khatwh Lab

الكود اللي ورا كل بوست في سلاسل خطوة التقنية على لينكدإن. شغّله على جهازك، قيسه، وخده في مشروعك.
التجربة التفاعلية بالأنيميشن على **[khatwh.com/lab](https://khatwh.com/lab/)**.

The code behind each post in Khatwh's LinkedIn tech series: run it, measure it, reuse it.

## السلاسل · Series

| السلسلة | التجربة | الحلقات |
|---|---|---|
| Big O في Flutter | [khatwh.com/lab/big-o](https://khatwh.com/lab/big-o) | 5 من 5 |
| Clean Code في Dart | [khatwh.com/lab/clean-code](https://khatwh.com/lab/clean-code) | الفصل 1 و2 و3 و4 و5 و6 و7 |
| أداء Flutter | [khatwh.com/lab/flutter-performance](https://khatwh.com/lab/flutter-performance) | 5 من 5 |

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

## Big O 2: الـ await اللي جوه loop

**التجربة:** [khatwh.com/lab/big-o/2](https://khatwh.com/lab/big-o/2)، وفيها بتبعت requests حقيقية من جهازك.

شاشة فيها آخر 50 طلب، وكل طلب جنبه اسم العميل. الـ 50 طلب جايين من 12 عميل بس:

```dart
for (final order in orders) {
  order.customer = await api.getCustomer(order.customerId);
}
```

ده 50 request، وكل واحد مستني اللي قبله يرجع. يعني الوقت = 50 × مدة الرحلة للسيرفر. الحل request واحد:

```dart
final ids = orders.map((o) => o.customerId).toSet().toList();
final customers = await api.getCustomers(ids);
final byId = {for (final c in customers) c.id: c};
```

ولو الـ API مش في إيدك، ابعت الـ 12 مع بعض بـ `Future.wait`.

```bash
dart run bin/big_o_02_round_trips.dart       # سيرفر وهمي، 100ms للرحلة
dart run bin/big_o_02_round_trips.dart 300   # جرّب رحلة أبطأ
```

بتطبع عدد الـ requests والوقت للطرق التلاتة. السيرفر هنا وهمي وكل رحلة بتاخد نفس الوقت، عشان الفرق يبان من غير
ما النت يدخل في الحسبة. للقياس الحقيقي من جهازك افتح التجربة.

| الملف | فيه إيه |
|---|---|
| [`lib/big_o/round_trips.dart`](lib/big_o/round_trips.dart) | الطرق التلاتة، وتسجيل وقت كل رحلة، والسيرفر الوهمي |
| [`test/big_o_02_round_trips_test.dart`](test/big_o_02_round_trips_test.dart) | الطرق التلاتة بتجيب نفس العملاء، بـ 50 و50 و1 request |
| [`bin/big_o_02_round_trips.dart`](bin/big_o_02_round_trips.dart) | القياس في الترمينال |

## Big O 3: الـ sort اللي جوه build

**التجربة:** [khatwh.com/lab/big-o/3](https://khatwh.com/lab/big-o/3)، وفيها تعمل scroll ثانية على جهازك وتقيس الـ sort في كل frame.

شاشة فيها 5,000 منتج مترتبين من الأرخص، وفوقها عنوان بيختفي وانت بتعمل scroll. الـ setState بتاعة العنوان
بتنادي build مع كل frame، والـ build بترتّب الليستة من الأول:

```dart
_scroll.addListener(() => setState(() => _offset = _scroll.offset));

@override
Widget build(BuildContext context) {
  final sorted = [...widget.products]..sort(byPrice);
  ...
}
```

ترتيب 5,000 منتج في Dart = 74,026 مقارنة، وثانية scroll = 60 build = 4,441,560 مقارنة، والمنتجات ماتغيرتش.
الحل إن الترتيب يحصل في `initState`، وتاني في `didUpdateWidget` لو المنتجات اتغيرت بس. بعدها الـ scroll بيعمل 0 مقارنة.

بس الـ setState على الـ scroll لسه بتبني الشاشة كلها مع كل frame. إسلام خليل اقترح في الكومنتات إن الـ offset يغيّر العنوان بس عن طريق `ValueNotifier`، فالشاشة بتتبني 0 مرة بدل 60.

| الملف | فيه إيه |
|---|---|
| [`lib/big_o/ep03/sort_in_build.dart`](lib/big_o/ep03/sort_in_build.dart) | الترتيب جوه build |
| [`lib/big_o/ep03/sort_once.dart`](lib/big_o/ep03/sort_once.dart) | الترتيب مرة واحدة لما المنتجات تتغير |
| [`lib/big_o/ep03/header_notifier.dart`](lib/big_o/ep03/header_notifier.dart) | اقتراح إسلام خليل: العنوان على ValueNotifier، فالشاشة مابتتبنيش مع الـ scroll |
| [`lib/big_o/sort_in_build.dart`](lib/big_o/sort_in_build.dart) | الـ 5,000 منتج، وعدّ المقارنات، وقياس وقت الـ sort |
| [`test/big_o_03_sort_in_build_test.dart`](test/big_o_03_sort_in_build_test.dart) | بيعمل scroll ثانية (60 frame) على الشاشات التلاتة ويعدّ الـ build والمقارنات: الترتيب جوه build بيعمل 4,441,560 مقارنة، والترتيب مرة واحدة 0، والاتنين بيبنوا الشاشة 60 مرة والكروت 1,253. مع الـ ValueNotifier الشاشة 0 والكروت 54 |

## Big O 4: البحث وانت بتكتب

**التجربة:** [khatwh.com/lab/big-o/4](https://khatwh.com/lab/big-o/4)، وفيها تكتب في البحث وتشوف كل حرف بياخد قد إيه على جهازك.

مربع بحث فوق 5,000 منتج، بيفلتر مع كل حرف:

```dart
onChanged: (query) {
  setState(() {
    results = products
        .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  });
}
```

كتابة laptop = 6 فلترات × 5,000 منتج = 30,000 اسم و60,000 toLowerCase، واليوزر بيبص على نتيجة آخر حرف بس.
الحل: الأسامي بالـ lowercase بتتجهز مرة واحدة لما الشاشة تفتح، والبحث بيستنى اليوزر يبطّل كتابة 300ms. النتيجة بحث واحد.

| الملف | فيه إيه |
|---|---|
| [`lib/big_o/ep04/search_every_letter.dart`](lib/big_o/ep04/search_every_letter.dart) | بحث مع كل حرف |
| [`lib/big_o/ep04/search_debounced.dart`](lib/big_o/ep04/search_debounced.dart) | أسامي متجهزة مرة واحدة + debounce |
| [`lib/big_o/search_as_you_type.dart`](lib/big_o/search_as_you_type.dart) | الـ 5,000 منتج، وعدّ الفحوصات والـ toLowerCase |
| [`test/big_o_04_search_as_you_type_test.dart`](test/big_o_04_search_as_you_type_test.dart) | بيكتب laptop حرف حرف في الشاشتين ويعدّ البحث والفحوصات |

## Big O 5: إمتى Big O مايفرقش

**التجربة:** [khatwh.com/lab/big-o/5](https://khatwh.com/lab/big-o/5)، وفيها تقيس البحث في List وفي Set على جهازك، من عنصر واحد لـ 1,024.

سلة مشتريات فيها 20 منتج. نسخة بتشيل List وMap عشان البحث يبقى O(1)، ونسخة بتشيل List بس.
مع 20 عنصر الفرق في البحث الواحد نانو ثواني، والنسخة الأولى فيها مكانين للداتا لازم يتحدّثوا مع كل تغيير.
القاعدة: قيس الأول، وحسّن الكود اللي بيشتغل كتير على داتا كبيرة.

| الملف | فيه إيه |
|---|---|
| [`lib/big_o/ep05/cart_with_index.dart`](lib/big_o/ep05/cart_with_index.dart) | السلة بـ List وMap |
| [`lib/big_o/ep05/cart_list.dart`](lib/big_o/ep05/cart_list.dart) | السلة بـ List واحدة |
| [`lib/big_o/when_big_o_doesnt_matter.dart`](lib/big_o/when_big_o_doesnt_matter.dart) | أحجام القياس، وحسبة كام بحث محتاج عشان تخسر frame، وملخص السلسلة |
| [`test/big_o_05_when_big_o_doesnt_matter_test.dart`](test/big_o_05_when_big_o_doesnt_matter_test.dart) | بيعدّ المقارنات، وبيتأكد إن السلتين بيدّوا نفس النتيجة، وبيحسب أرقام ملخص السلسلة من كود الحلقات 1 لـ 4 |

## Clean Code 1: تمن كود الاسباجتي

**التجربة:** [khatwh.com/lab/clean-code/1](https://khatwh.com/lab/clean-code/1)، وفيها تدوس «ضيف الشحن المجاني» وتشوف كل سطر اتغيّر.

الفصل الأول من كتاب Clean Code لـ Robert C. Martin، مطبّق على كود صفحة دفع في متجر. نفس الحسبة مكتوبة بطريقتين:

- **كود اسباجتي** ([`messy_before.dart`](lib/clean_code/ch01/messy_before.dart)): الحسبة كلها في function واحدة، وأسامي زي t و c و sh، وقاعدة الشحن مكتوبة مرتين: في calc وفي invoiceLine.
- **كود نضيف** ([`clean_before.dart`](lib/clean_code/ch01/clean_before.dart)): كل قاعدة في function ليها اسم: discountFor وshippingFee وorderTotal.

بعدها نضيف ميزة: شحن مجاني للطلبات فوق 1000 جنيه. في كود الاسباجتي اتغيّر 16 سطر في مكانين، وفي الكود النضيف سطر واحد:

```dart
if (order.subtotal >= 1000) return 0;
```

| الملف | فيه إيه |
|---|---|
| [`lib/clean_code/ch01/`](lib/clean_code/ch01/) | الطريقتين قبل الميزة وبعدها (4 ملفات) |
| [`lib/clean_code/line_diff.dart`](lib/clean_code/line_diff.dart) | بيقارن الكود قبل وبعد سطر سطر، بنفس فكرة `git diff`، ويعدّ السطور اللي اتغيّرت |
| [`test/clean_code_01_test.dart`](test/clean_code_01_test.dart) | الطريقتين بيطلعوا نفس الإجمالي ونفس سطر الفاتورة في 72 طلب (3 مدن × 4 حالات للكوبون × 6 سلات)، قبل الميزة وبعدها، والعدّ 16 سطر مقابل سطر واحد |

## Clean Code 2: الأسامي

**التجربة:** [khatwh.com/lab/clean-code/2](https://khatwh.com/lab/clean-code/2)، وفيها تختار سلة وكوبون وتقارن الفاتورة في النسختين.

نفس كود صفحة الدفع بتاع الفصل الأول. الـ function اللي اسمها `discount` بترجع نسبة (10 أو 20)، والإجمالي بيتحسب صح.
بعدين حد ضاف سطر الخصم في الفاتورة واستخدمها كمبلغ:

```dart
return 'الخصم: ${money(discount(order))} جنيه';
```

طلب بـ 1306.50 جنيه بكوبون SAVE20 فاتورته بتقول «الخصم: 20 جنيه»، والخصم الحقيقي 261.30. الحل اسمين: `discountPercent` و`discountAmount`.

| الملف | فيه إيه |
|---|---|
| [`lib/clean_code/ch02/lying_name.dart`](lib/clean_code/ch02/lying_name.dart) | النسخة اللي فيها `discount` |
| [`lib/clean_code/ch02/honest_names.dart`](lib/clean_code/ch02/honest_names.dart) | النسخة بـ `discountPercent` و`discountAmount` |
| [`lib/clean_code/ch02/order.dart`](lib/clean_code/ch02/order.dart) | الطلب والشحن وطريقة كتابة الفلوس |
| [`test/clean_code_02_test.dart`](test/clean_code_02_test.dart) | الـ 72 طلب: الإجمالي واحد في النسختين، وسطر الخصم غلط في 27 فاتورة |

## Clean Code 3: الـ functions

**التجربة:** [khatwh.com/lab/clean-code/3](https://khatwh.com/lab/clean-code/3)، وفيها تختار تغيير في قواعد المتجر وتشوف الـ tests اللي وقعت في كل نسخة.

نفس صفحة الدفع. مرة الحسبة كلها في function واحدة `total` (بتجمع وبتخصم وبتحسب الشحن وبتضيف الضريبة)،
ومرة في functions صغيرة كل واحدة بتعمل حاجة واحدة: `discountAmount` و`shippingFee` و`withVat` و`orderTotal`.
النسختين بيطلعوا نفس الإجمالي. الكبيرة ليها 72 test (واحد لكل طلب)، والصغيرة 11.
لما الضريبة تبقى 15%، بيقع 72 test في الكبيرة و2 بس في الصغيرة، وأول رسالة بتقولك اسم القاعدة اللي اتغيّرت.

| الملف | فيه إيه |
|---|---|
| [`lib/clean_code/ch03/one_function.dart`](lib/clean_code/ch03/one_function.dart) | الحسبة كلها في function واحدة |
| [`lib/clean_code/ch03/small_functions.dart`](lib/clean_code/ch03/small_functions.dart) | كل function بتعمل حاجة واحدة |
| [`lib/clean_code/ch03/store.dart`](lib/clean_code/ch03/store.dart) | الطلب، وقواعد المتجر (`StoreRules`) اللي بتتغيّر |
| [`lib/clean_code/one_thing.dart`](lib/clean_code/one_thing.dart) | الـ tests بتاعة النسختين (72 و11) والتغييرات الأربعة |
| [`test/clean_code_03_test.dart`](test/clean_code_03_test.dart) | بيغيّر كل قاعدة ويعدّ الـ tests اللي وقعت: 72/2، 24/1، 6/1، 18/1 |

## Clean Code 4: الكومنتات

**التجربة:** [khatwh.com/lab/clean-code/4](https://khatwh.com/lab/clean-code/4)، وفيها تطبّق تعديلات البيزنس واحد ورا التاني وتشوف أنهي كومنت لسه بيقول الحقيقة.

نفس صفحة الدفع بتاعة الفصل 3. مرة بكومنت فوق كل function (5 كومنتات فيها أرقام)، ومرة بكومنت واحد بيقول ليه.
بعد نفس الـ 4 تعديلات، 4 كومنتات من 5 بقوا بيقولوا أرقام قديمة، والكومنت الواحد فضل صح لأنه مافيهوش ولا رقم.
طلب بـ 999 جنيه في إسكندرية بكوبون SAVE20: الكومنتات بتقول 979.49، والكود بيحسب 1,229.35.

| الملف | فيه إيه |
|---|---|
| [`lib/clean_code/ch04/with_comments.dart`](lib/clean_code/ch04/with_comments.dart) | كومنت فوق كل function |
| [`lib/clean_code/ch04/without_comments.dart`](lib/clean_code/ch04/without_comments.dart) | كومنت واحد، على حاجة الكود مايقدرش يقولها |
| [`lib/clean_code/ch04/store.dart`](lib/clean_code/ch04/store.dart) | الطلب، وقواعد المتجر (`StoreRules`) |
| [`lib/clean_code/ch04/comment_drift.dart`](lib/clean_code/ch04/comment_drift.dart) | بيراجع كل كومنت بتشغيل الكود اللي تحته، بعد كل تعديل |
| [`test/clean_code_04_test.dart`](test/clean_code_04_test.dart) | الكومنتات اللي بتكدب بعد كل تعديل: 0، 1، 2، 3، 4، والكومنت الواحد 0 كل مرة |

## Clean Code 5: الـ formatting

**التجربة:** [khatwh.com/lab/clean-code/5](https://khatwh.com/lab/clean-code/5)، وفيها تعدّل الحرف وتحفظ وتشوف الـ diff في الملفين.

نفس صفحة الدفع. كوبون SAVE20 بقى ياخد الطلب اللي على 500 جنيه بالظبط، يعني `>` تبقى `>=`: حرف واحد.
لو الملف مكتوب بستايل صاحبه والـ editor عامل Format On Save، الـ diff بيطلع 37 سطر (19 اتضافوا و18 اتشالوا)،
و git blame بيقول إن اللي عدّل كتب 19 سطر من 26. ولو الملف متفرمت من الأول، الـ diff سطر اتشال وسطر اتضاف.

| الملف | فيه إيه |
|---|---|
| [`lib/clean_code/ch05/unformatted.dart`](lib/clean_code/ch05/unformatted.dart) | الملف بستايل صاحبه، من غير dart format |
| [`lib/clean_code/ch05/formatted.dart`](lib/clean_code/ch05/formatted.dart) | نفس الكود بعد dart format |
| [`lib/clean_code/ch05/after_change.dart`](lib/clean_code/ch05/after_change.dart) | الملف بعد التعديل والحفظ، وهو هو في الحالتين |
| [`test/clean_code_05_test.dart`](test/clean_code_05_test.dart) | بيعدّ سطور الـ diff في الحالتين (37 و2)، وبيشغّل dart format عشان يتأكد مين متفرمت |

## Clean Code 6: الـ object والـ data structure

**التجربة:** [khatwh.com/lab/clean-code/6](https://khatwh.com/lab/clean-code/6)، وفيها تختار التعديل وتشوف الكود اللي بيتغيّر في كل طريقة.

نفس صفحة الدفع مكتوبة بطريقتين: data structure (الكلاس شايل بيانات بس، والحسابات في functions برّه)،
وobject (الكلاس مخبّي بياناته، وبيعمل حساباته بنفسه). النتيجة واحدة، والفرق بيظهر مع التعديل:

| التعديل | data structure | object |
|---|---|---|
| طريقة دفع جديدة (التقسيط) | 3 functions قديمة اتعدّلت | 0 |
| معلومة جديدة لكل طريقة (الدفع فوري ولا بعدين) | 0 | 4 أماكن: الـ interface والـ 3 كلاسات |

الرسوم في المثال أرقام للتجربة.

| الملف | فيه إيه |
|---|---|
| [`lib/clean_code/ch06/data.dart`](lib/clean_code/ch06/data.dart) | الـ data structure، ومعاه نسخة بعد كل تعديل: `data_new_method.dart` و`data_new_question.dart` |
| [`lib/clean_code/ch06/objects.dart`](lib/clean_code/ch06/objects.dart) | الـ object، ومعاه نسخة بعد كل تعديل: `objects_new_method.dart` و`objects_new_question.dart` |
| [`lib/clean_code/edited_parts.dart`](lib/clean_code/edited_parts.dart) | بيعدّ الأماكن القديمة اللي اتعدّلت بين نسختين |
| [`test/clean_code_06_test.dart`](test/clean_code_06_test.dart) | الأرقام اللي فوق، وإن الـ analyzer بيحدّد الـ 3 أماكن الناقصة لما الكلاس الأب sealed |

## Clean Code 7: التعامل مع الأخطاء

شاشة «طلباتي» بتنادي function فيها `catch (e) { return []; }`. في 5 حالات مختلفة (عميل جديد، مفيش إنترنت،
الـ session انتهت، السيرفر واقع، field اسمه اتغيّر) الشاشة بتقول نفس الجملة: «ماعندكش طلبات لسه».
الحل: نمسك الأخطاء المتوقعة بس، ونترجمها لأنواع بتاعتنا تحت sealed class، والـ bug يفضل ظاهر.

| الملف | فيه إيه |
|---|---|
| [`lib/clean_code/ch07/swallowed.dart`](lib/clean_code/ch07/swallowed.dart) | الـ catch اللي بترجّع ليستة فاضية |
| [`lib/clean_code/ch07/translated.dart`](lib/clean_code/ch07/translated.dart) | الأخطاء المترجمة، ورسالة لكل نوع |
| [`lib/clean_code/ch07/api.dart`](lib/clean_code/ch07/api.dart) | الـ 5 حالات |
| [`test/clean_code_07_test.dart`](test/clean_code_07_test.dart) | جملة واحدة قبل، و4 جمل بعد، والـ bug بيوصل كـ `TypeError` |

## أداء Flutter 1: الـ setState اللي فوق الشاشة كلها

**التجربة:** [khatwh.com/lab/flutter-performance/1](https://khatwh.com/lab/flutter-performance/1)، وفيها تشغّل العداد وتشوف كل كارت وهو بيتبني.

الصفحة الرئيسية في متجر: فوقها عداد للعرض «العرض بيخلص بعد 00:59:59» بينقص كل ثانية، وتحته 20 منتج.
لو الـ Timer والـ setState في الـ State بتاعة الشاشة، كل ثانية الشاشة كلها بتتبني، ومعاها الـ 20 كارت:

```dart
_timer = Timer.periodic(const Duration(seconds: 1), (_) {
  setState(() => _left -= const Duration(seconds: 1));
});
```

ده 21 build كل ثانية (الشاشة 1 + الكروت 20)، يعني 1,260 في الدقيقة. الحل إن العداد يبقى widget لوحده
(`SaleCountdown`) والـ setState جواه، فكل ثانية العداد بس اللي بيتبني: 60 في الدقيقة.

| الملف | فيه إيه |
|---|---|
| [`lib/flutter_performance/ep01/whole_screen.dart`](lib/flutter_performance/ep01/whole_screen.dart) | الـ setState في الشاشة كلها |
| [`lib/flutter_performance/ep01/countdown_only.dart`](lib/flutter_performance/ep01/countdown_only.dart) | الـ setState في العداد بس |
| [`test/flutter_performance_01_test.dart`](test/flutter_performance_01_test.dart) | بيشغّل الشاشتين دقيقة ويعدّ كل build بـ `debugOnRebuildDirtyWidget`: 1,260 مقابل 60 |

## أداء Flutter 2: الـ const

**التجربة:** [khatwh.com/lab/flutter-performance/2](https://khatwh.com/lab/flutter-performance/2)، وفيها تضغط + وتشوف كل سطر وهو بيتبني، من غير const وبيها.

صفحة منتج فيها الكمية والإجمالي، وتحتهم 4 سطور ثابتة (`InfoRow`): التوصيل، والاسترجاع، والدفع، وخدمة العملاء.
من غير const، كل ضغطة على + بتبني 230 widget، منهم 118 جوه السطور الثابتة والـ Divider.
بـ `const` قبلهم، Dart بيعمل الـ object مرة واحدة وFlutter مابيبنيهوش تاني: 112 widget في الضغطة.

| الملف | فيه إيه |
|---|---|
| [`lib/flutter_performance/ep02/without_const.dart`](lib/flutter_performance/ep02/without_const.dart) | السطور الثابتة من غير const |
| [`lib/flutter_performance/ep02/with_const.dart`](lib/flutter_performance/ep02/with_const.dart) | نفس الصفحة بـ const |
| [`lib/flutter_performance/ep02/product.dart`](lib/flutter_performance/ep02/product.dart) | المنتج، وزرار الكمية، والـ `InfoRow` |
| [`test/flutter_performance_02_test.dart`](test/flutter_performance_02_test.dart) | بيضغط + ويعدّ كل widget بتتبني: 230 مقابل 112 |

## أداء Flutter 3: الصور

**التجربة:** [khatwh.com/lab/flutter-performance/3](https://khatwh.com/lab/flutter-performance/3)، وفيها تفك نفس الصورة على جهازك وتشوف حجمها في الميموري.

صورة كاميرا 4000×3000 معروضة في كارت 160×120. من غير `cacheWidth` بتتفك بحجمها الكامل:
4000 × 3000 × 4 bytes = 45.8 ميجا. بـ `cacheWidth: (160 * dpr).round()` على شاشة 3x بتتفك على 480 × 360 = 0.66 ميجا.

| الملف | فيه إيه |
|---|---|
| [`lib/flutter_performance/ep03/without_cache_width.dart`](lib/flutter_performance/ep03/without_cache_width.dart) | الكارت من غير cacheWidth |
| [`lib/flutter_performance/ep03/with_cache_width.dart`](lib/flutter_performance/ep03/with_cache_width.dart) | الكارت بـ cacheWidth على قد الشاشة |
| [`lib/flutter_performance/decode_size.dart`](lib/flutter_performance/decode_size.dart) | حسبة الـ bytes والـ ImageCache |
| [`test/flutter_performance_03_test.dart`](test/flutter_performance_03_test.dart) | بيدّي Image.network صورة JPEG حقيقية ([`assets/camera-photo.jpg`](assets/camera-photo.jpg)) ويقرا الحجم اللي Flutter فكّها بيه |

## أداء Flutter 4: الليستات الطويلة

**التجربة:** [khatwh.com/lab/flutter-performance/4](https://khatwh.com/lab/flutter-performance/4)، وفيها تفتح الشاشة بالطريقتين وتعدّ الكروت اللي اتبنت وانت بتعمل scroll.

شاشة عروض: عنوان فوق، وتحته 1,000 منتج. `ListView.builder` جوه `Column` بـ `shrinkWrap: true` (عشان إيرور الـ unbounded height يختفي) بيبني الـ 1,000 كارت أول ما الشاشة تفتح، والشاشة بتعرض 15 بس.
`CustomScrollView` فيه العنوان و`SliverList.builder` بيبني 19 (الـ 15 الظاهرين و4 تحتهم)، زي `ListView.builder` لوحدها.

| الشاشة | كروت اتبنت | widgets | فتح الشاشة | ميموري |
|---|---|---|---|---|
| `Column` + for loop | 1,000 | 26,000 | 125ms | 47MB |
| `ListView.builder` + `shrinkWrap` جوه `Column` | 1,000 | 31,000 | 150ms | 52MB |
| `ListView.builder` لوحدها | 19 | 589 | 3.0ms | أقل من 3MB |
| `CustomScrollView` + `SliverList.builder` | 19 | 589 | 2.5ms | أقل من 3MB |

الكروت والـ widgets من الـ test على موبايل 390×844. الوقت والميموري من `tool/fp04_resources.dart`: تشغيل حقيقي في profile mode على لابتوب Windows (Intel i7-13650HX)، الوسيط من 7 مرات، واتكرر في 4 تشغيلات منفصلة (أول قياس كان أبطأ بحوالي الضعف، والأرقام دي هي اللي اتكررت). الوقت هو وقت الـ UI thread للـ frame اللي فتح الشاشة، والميموري هي الـ Dart heap بعد GC. على موبايل الأوقات أطول.

| الملف | فيه إيه |
|---|---|
| [`lib/flutter_performance/ep04/column_list.dart`](lib/flutter_performance/ep04/column_list.dart) | Column جوه SingleChildScrollView |
| [`lib/flutter_performance/ep04/builder_list.dart`](lib/flutter_performance/ep04/builder_list.dart) | ListView.builder |
| [`lib/flutter_performance/ep04/shrink_wrap_list.dart`](lib/flutter_performance/ep04/shrink_wrap_list.dart) | عنوان + ListView.builder بـ shrinkWrap جوه Column |
| [`lib/flutter_performance/ep04/sliver_list.dart`](lib/flutter_performance/ep04/sliver_list.dart) | عنوان + SliverList.builder في CustomScrollView واحد |
| [`lib/flutter_performance/ep04/product.dart`](lib/flutter_performance/ep04/product.dart) | المنتج والكارت (`ProductTile`) |
| [`lib/flutter_performance/long_list.dart`](lib/flutter_performance/long_list.dart) | الأرقام المتثبتة: الكروت والـ widgets والوقت والميموري |
| [`test/flutter_performance_04_test.dart`](test/flutter_performance_04_test.dart) | بيفتح الشاشتين ويعدّ الكروت اللي اتبنت واللي عايشة، ومعاهم `ListView(children:)` والـ `shrinkWrap` والـ `SliverList.builder` |
| [`tool/fp04_resources.dart`](tool/fp04_resources.dart) | بيقيس وقت فتح كل شاشة والميموري في profile mode: `flutter run -d windows --profile -t tool/fp04_resources.dart` |

## أداء Flutter 5: الـ scroll سلس، والصور بتظهر متأخرة

**التجربة:** [khatwh.com/lab/flutter-performance/5](https://khatwh.com/lab/flutter-performance/5)، وفيها تفتح الليستة وتشوف الـ frames من جهازك.

ليستة فيها 1,000 منتج على موبايل حقيقي شاشته 120Hz (كل frame عنده 8.3ms)، في profile mode. كل طريقة اتجرّبت 7 مرات بنفس الـ scroll لمدة 4 ثواني، والأرقام هي الوسيط:

| الليستة | frames بطيئة | الصورة بتظهر بعد | أبطأ frame في الفتح |
|---|---|---|---|
| `Column` من غير صور | 173 من 174 | | 201.9ms |
| `ListView.builder` من غير صور | 0 من 482 | | 10.8ms |
| `ListView.builder` وصورة الكاميرا بحجمها الأصلي | 3 من 484 | 116ms | 11.2ms |
| نفس الصورة بـ `cacheWidth` | 0 من 482 | 24ms | 9.6ms |
| نسخة صغيرة جاهزة (480×360) | 0 من 482 | 8ms | 10.6ms |

الصور كانت ملفات محفوظة على الموبايل، يعني من غير وقت نت. وبـ `Image.memory` أبطأ frame في الفتح كان 20.7ms، لأنها بتنسخ بيانات كل صورة على الـ UI thread. الأرقام من موبايل واحد، وهتختلف حسب الجهاز.

| الملف | فيه إيه |
|---|---|
| [`lib/flutter_performance/ep05/frame_watch.dart`](lib/flutter_performance/ep05/frame_watch.dart) | بيطبع كل frame عدّى وقته، جوه الأبلكيشن |
| [`lib/flutter_performance/photo_list_phone.dart`](lib/flutter_performance/photo_list_phone.dart) | الأرقام المتثبتة من القياس |
| [`tool/fp05_frames.dart`](tool/fp05_frames.dart) | القياس نفسه: `flutter create --platforms=android .` مرة واحدة، وبعدين `flutter run --profile -t tool/fp05_frames.dart` |
| [`tool/fp05_frames.results.jsonl`](tool/fp05_frames.results.jsonl) | كل الجولات الخام |
| [`test/flutter_performance_05_test.dart`](test/flutter_performance_05_test.dart) | بيتأكد إن الأرقام هي الوسيط من الجولات، وإن `watchFrames` بيطبع البطيء بس |

## تشغيل · Run

محتاج Flutter 3.47 أو أحدث (جواه Dart). حلقات Big O 1 و2 وClean Code بتشتغل بـ Dart لوحده، وBig O 3 وحلقات أداء Flutter محتاجة Flutter.

```bash
flutter pub get
flutter test                          # النسختين بيطلعوا نفس النتيجة، والأرقام مظبوطة
dart run bin/big_o_01_contains.dart   # القياس على جهازك
dart run bin/big_o_02_round_trips.dart
```

كل حلقة جديدة بتنزل هنا بنفس الشكل: ملف في `lib/<series>/`، وtest، وأمر في `bin/`.

---

[Khatwh](https://khatwh.com) · عمله محمد عبد اللطيف · MIT License
