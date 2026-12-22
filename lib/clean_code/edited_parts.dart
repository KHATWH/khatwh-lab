/// The top-level parts of a formatted Dart file (a class or a function), keyed by the line each starts with.
/// Doc comments belong to the part under them.
Map<String, String> partsOf(String source) {
  final parts = <String, String>{};
  for (final block in source.trim().split(RegExp(r'\r?\n\s*\r?\n'))) {
    final code = block.split(RegExp(r'\r?\n')).where((l) => !l.startsWith('///')).toList();
    if (code.isNotEmpty) parts[code.first] = code.join('\n');
  }
  return parts;
}

/// How many parts that already worked had to be opened and changed, and how many are new.
({int edited, int added}) partsTouched(String before, String after) {
  final old = partsOf(before);
  var edited = 0, added = 0;
  partsOf(after).forEach((name, code) {
    if (!old.containsKey(name)) {
      added++;
    } else if (old[name] != code) {
      edited++;
    }
  });
  return (edited: edited, added: added);
}
