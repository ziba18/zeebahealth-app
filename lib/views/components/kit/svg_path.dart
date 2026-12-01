// A small SVG path-data parser (M L H V C S Q T A Z, absolute and relative) → dart:ui Path.
// Used by ZIcon so the Lucide icons are plain cached Paths drawn by a CustomPainter: synchronous on the first
// frame (no async picture load, no flash in lists) and cheap at 120 Hz. Kept inside the kit on purpose: it only
// has to understand the path data we ship.
import 'dart:ui';

Path parseSvgPath(String d) {
  final p = Path();
  final t = _Tokens(d);
  var cx = 0.0, cy = 0.0; // current point
  var sx = 0.0, sy = 0.0; // subpath start
  var lcx = 0.0, lcy = 0.0; // last control point (for S / T)
  var lastCmd = '';
  String? cmd;
  while (true) {
    t.skipSeparators();
    if (t.done) break;
    if (t.peekIsCommand) {
      cmd = t.readCommand();
    } else if (cmd == null) {
      break; // malformed: numbers before any command
    } else if (cmd == 'M') {
      cmd = 'L'; // extra pairs after a moveto are linetos
    } else if (cmd == 'm') {
      cmd = 'l';
    }
    final c = cmd;
    final rel = c == c.toLowerCase();
    final ox = rel ? cx : 0.0, oy = rel ? cy : 0.0;
    switch (c.toUpperCase()) {
      case 'M':
        cx = ox + t.num();
        cy = oy + t.num();
        sx = cx;
        sy = cy;
        p.moveTo(cx, cy);
      case 'L':
        cx = ox + t.num();
        cy = oy + t.num();
        p.lineTo(cx, cy);
      case 'H':
        cx = ox + t.num();
        p.lineTo(cx, cy);
      case 'V':
        cy = oy + t.num();
        p.lineTo(cx, cy);
      case 'C':
        final x1 = ox + t.num(), y1 = oy + t.num();
        final x2 = ox + t.num(), y2 = oy + t.num();
        cx = ox + t.num();
        cy = oy + t.num();
        p.cubicTo(x1, y1, x2, y2, cx, cy);
        lcx = x2;
        lcy = y2;
      case 'S':
        final smooth = 'CcSs'.contains(lastCmd);
        final x1 = smooth ? 2 * cx - lcx : cx, y1 = smooth ? 2 * cy - lcy : cy;
        final x2 = ox + t.num(), y2 = oy + t.num();
        cx = ox + t.num();
        cy = oy + t.num();
        p.cubicTo(x1, y1, x2, y2, cx, cy);
        lcx = x2;
        lcy = y2;
      case 'Q':
        final x1 = ox + t.num(), y1 = oy + t.num();
        cx = ox + t.num();
        cy = oy + t.num();
        p.quadraticBezierTo(x1, y1, cx, cy);
        lcx = x1;
        lcy = y1;
      case 'T':
        final smooth = 'QqTt'.contains(lastCmd);
        final x1 = smooth ? 2 * cx - lcx : cx, y1 = smooth ? 2 * cy - lcy : cy;
        cx = ox + t.num();
        cy = oy + t.num();
        p.quadraticBezierTo(x1, y1, cx, cy);
        lcx = x1;
        lcy = y1;
      case 'A':
        final rx = t.num(), ry = t.num(), rot = t.num();
        final large = t.flag(), sweep = t.flag();
        cx = ox + t.num();
        cy = oy + t.num();
        p.arcToPoint(
          Offset(cx, cy),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
      case 'Z':
        p.close();
        cx = sx;
        cy = sy;
    }
    lastCmd = c;
  }
  return p;
}

class _Tokens {
  _Tokens(this.s);
  final String s;
  int i = 0;

  bool get done => i >= s.length;
  bool get peekIsCommand => !done && 'MmLlHhVvCcSsQqTtAaZz'.contains(s[i]);

  void skipSeparators() {
    while (!done &&
        (s[i] == ' ' ||
            s[i] == ',' ||
            s[i] == '\n' ||
            s[i] == '\t' ||
            s[i] == '\r')) {
      i++;
    }
  }

  String readCommand() => s[i++];

  /// Arc flags may be written without separators ("a1 1 0 0110 10").
  bool flag() {
    skipSeparators();
    return s[i++] == '1';
  }

  double num() {
    skipSeparators();
    final start = i;
    if (!done && (s[i] == '-' || s[i] == '+')) i++;
    var seenDot = false, seenExp = false;
    while (!done) {
      final ch = s[i];
      final code = ch.codeUnitAt(0);
      if (code >= 48 && code <= 57) {
        i++;
      } else if (ch == '.' && !seenDot && !seenExp) {
        seenDot = true;
        i++;
      } else if ((ch == 'e' || ch == 'E') && !seenExp) {
        seenExp = true;
        i++;
        if (!done && (s[i] == '-' || s[i] == '+')) i++;
      } else {
        break;
      }
    }
    return double.parse(s.substring(start, i));
  }
}
