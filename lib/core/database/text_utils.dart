import 'dart:math';

String normalize(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

int levenshtein(String a, String b) {
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = [i, ...List.filled(b.length, 0)];
    for (var j = 1; j <= b.length; j++) {
      cur[j] = min(min(cur[j - 1] + 1, prev[j] + 1), prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1));
    }
    prev = cur;
  }
  return prev.last;
}

/// Skor makin kecil makin cocok; null berarti tidak cocok.
int? fuzzyScore(String query, String name) {
  var total = 0;
  final words = name.split(' ');
  for (final q in query.split(' ')) {
    int? best;
    for (final w in words) {
      final int? s = w.startsWith(q)
          ? 0
          : q.length >= 4 && levenshtein(q, w) <= (q.length >= 7 ? 2 : 1) ? 2 : null;
      if (s != null && (best == null || s < best)) best = s;
    }
    if (best == null) return null;
    total += best;
  }
  return total;
}
