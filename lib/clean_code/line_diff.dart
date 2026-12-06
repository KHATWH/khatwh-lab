/// Clean Code episode 1: what one feature costs in messy code and in clean code, counted from
/// the code itself. A line diff (longest common subsequence), the same idea as `git diff`.
///
/// Pure Dart, no Flutter imports.
library;

enum Change { same, added, removed }

class DiffLine {
  const DiffLine(this.change, this.text);

  final Change change;
  final String text;
}

/// The lines of [after] and [before] in order, each marked same, added or removed.
List<DiffLine> diffLines(String before, String after) {
  final a = _lines(before), b = _lines(after);
  // lcs[i][j]: length of the longest common subsequence of a[i..] and b[j..].
  final lcs = List.generate(a.length + 1, (_) => List.filled(b.length + 1, 0));
  for (var i = a.length - 1; i >= 0; i--) {
    for (var j = b.length - 1; j >= 0; j--) {
      lcs[i][j] = a[i] == b[j] ? lcs[i + 1][j + 1] + 1 : (lcs[i + 1][j] >= lcs[i][j + 1] ? lcs[i + 1][j] : lcs[i][j + 1]);
    }
  }
  final out = <DiffLine>[];
  var i = 0, j = 0;
  while (i < a.length && j < b.length) {
    if (a[i] == b[j]) {
      out.add(DiffLine(Change.same, a[i]));
      i++;
      j++;
    } else if (lcs[i + 1][j] >= lcs[i][j + 1]) {
      out.add(DiffLine(Change.removed, a[i++]));
    } else {
      out.add(DiffLine(Change.added, b[j++]));
    }
  }
  while (i < a.length) {
    out.add(DiffLine(Change.removed, a[i++]));
  }
  while (j < b.length) {
    out.add(DiffLine(Change.added, b[j++]));
  }
  return out;
}

List<String> _lines(String s) {
  final lines = s.replaceAll('\r\n', '\n').split('\n');
  while (lines.isNotEmpty && lines.last.isEmpty) {
    lines.removeLast();
  }
  return lines;
}

/// What a change cost: lines added, lines removed, and the top-level declarations it touched.
class ChangeCost {
  const ChangeCost({required this.added, required this.removed, required this.declarations});

  final int added;
  final int removed;

  /// Names of the top-level functions and classes the change went into.
  final List<String> declarations;

  int get touched => added + removed;
}

final _declaration = RegExp(r'^(?:class\s+(\w+)|[\w<>?, ]+?\s+(\w+)\s*\()');

ChangeCost costOf(List<DiffLine> diff) {
  var added = 0, removed = 0;
  final declarations = <String>[];
  String? current;
  for (final line in diff) {
    // A line that starts at column 0 and opens a class or function begins a new declaration.
    final m = _declaration.firstMatch(line.text);
    if (m != null && !line.text.startsWith(' ')) current = m.group(1) ?? m.group(2);
    if (line.change == Change.same) continue;
    if (line.change == Change.added) added++;
    if (line.change == Change.removed) removed++;
    if (current != null && !declarations.contains(current)) declarations.add(current);
  }
  return ChangeCost(added: added, removed: removed, declarations: declarations);
}
