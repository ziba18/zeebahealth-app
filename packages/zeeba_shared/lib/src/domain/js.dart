// Small helpers that make Dart behave like the JavaScript the domain layer was ported from. Kept in one
// place so every port uses the same rule:
//   - `jsNum`: JS prints 7 (even when it is 7.0) as "7"; Dart prints a double as "7.0".
//   - `stableSorted`: JS Array.prototype.sort is stable; Dart's List.sort is not guaranteed to be. Several
//     orders rely on ties keeping their first-seen order (impactDays, pickQuotes, …).
//   - `localeCompare`: an approximation of JS String.localeCompare for the plain English labels compared here
//     (body zones, chip labels): case-insensitive first, then by code unit.
//   - `jsSlice`: String.prototype.slice semantics (negative and out-of-range indices are clamped).

/// A number as JS template strings print it: integral values without ".0".
String jsNum(num n) {
  if (n is int) return '$n';
  if (n.isFinite && n == n.truncateToDouble()) return n.toInt().toString();
  return '$n';
}

/// A stable sort (merge sort over an index-decorated copy), returning a new list.
List<T> stableSorted<T>(Iterable<T> items, int Function(T a, T b) compare) {
  final list = items.toList();
  final idx = List<int>.generate(list.length, (i) => i);
  idx.sort((a, b) {
    final c = compare(list[a], list[b]);
    return c != 0 ? c : a - b;
  });
  return [for (final i in idx) list[i]];
}

/// Approximation of JS `a.localeCompare(b)` for plain labels.
int localeCompare(String a, String b) {
  final c = a.toLowerCase().compareTo(b.toLowerCase());
  if (c != 0) return c;
  return a.compareTo(b);
}

/// JS `s.slice(start, end)`.
String jsSlice(String s, int start, [int? end]) {
  final len = s.length;
  var a = start < 0 ? len + start : start;
  var b = end == null ? len : (end < 0 ? len + end : end);
  if (a < 0) a = 0;
  if (a > len) a = len;
  if (b < 0) b = 0;
  if (b > len) b = len;
  return b <= a ? '' : s.substring(a, b);
}

/// JS `Math.round` (halves round towards +infinity).
int jsRound(num n) => (n + 0.5).floor();

/// JS `s.charAt(0).toUpperCase() + s.slice(1)`.
String capFirst(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
