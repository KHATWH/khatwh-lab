double calc(List<Map<String, dynamic>> items, String? c, String city) {
  double t = 0;
  for (var i = 0; i < items.length; i++) {
    t = t + items[i]['p'] * items[i]['q'];
  }
  double sub = t;
  if (c != null) {
    if (c == 'SAVE10') {
      t = t - t * 0.1;
    } else if (c == 'SAVE20') {
      if (t > 500) {
        t = t - t * 0.2;
      }
    }
  }
  if (sub < 1000) {
    if (city == 'cairo' || city == 'giza') {
      t = t + 30;
    } else {
      t = t + 60;
    }
  }
  return t + t * 0.14;
}

String invoiceLine(List<Map<String, dynamic>> items, String city) {
  double s = 0;
  for (var i = 0; i < items.length; i++) {
    s = s + items[i]['p'] * items[i]['q'];
  }
  var sh = 60;
  if (city == 'cairo' || city == 'giza') sh = 30;
  if (s >= 1000) sh = 0;
  return 'الشحن: $sh جنيه';
}
