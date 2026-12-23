// ClayIcon — small soft-3D illustrations that sit beside Wren (onboarding, welcome, Today).
// Port of rn_legacy/components/zeeba/art/ClayIcon.tsx: the same hand-drawn SVG (gradients, clip paths and plain
// shapes only; no filters, no images), built here as an SVG string per icon and drawn with flutter_svg.
// One light for the whole family, as on Wren: key light from the top left, pink rim light on the lower right,
// plum shadows rather than black, a soft contact shadow, hard highlights only on glossy parts.
// Colours are fixed (never the app's tokens) and chosen to read on the light and the dark canvas.
//
// Performance: each icon's SVG string is built once and memoised, and flutter_svg caches the parsed picture by
// that string, so repeat uses are a cached picture draw inside a RepaintBoundary. These are decorative
// illustrations (a handful per screen), so the first-use async parse is fine here; ZIcon (lists) is synchronous.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum ClayIconName {
  record,
  prove,
  reach,
  bell,
  calendar,
  lock,
  heart,
  pencil,
  sparkle,
  doctor,
  moon,
  sun,

  /// Pain, bleeding and a medicine: the pictures in the white tiles of the log pages (18 Dec 2026).
  bolt,
  drop,
  pill,
}

// The two main ones are the blue and the crimson of the look chosen on 23 Dec 2026 (kit/marble.dart).
// Each material as [highlight, lit side, local colour, shadow side].
const _t = {
  'burg': ['#8FA6F2', '#4C6BDF', '#153CC5', '#0A2180'],
  'rasp': ['#F59AB0', '#DB3A60', '#B90F36', '#70061E'],
  'bone': ['#FFFFFF', '#FBF0EC', '#EBD5D2', '#C7A3A8'],
  'gold': ['#FFF0B8', '#FFD166', '#F6A93B', '#C4702B'],
  'moon': ['#FFFBE6', '#FFE9A6', '#F9C861', '#C98B3A'],
  'peach': ['#FFD9C7', '#FFAE8E', '#F58463', '#C25A48'],
  'teal': ['#A5E3D8', '#5EBFB3', '#2F958F', '#1D6168'],
  'wood': ['#FFEEDB', '#F5D3AB', '#E0AC7E', '#B37F58'],
};
const _ink = '#4A0B28'; // ambient occlusion: deep plum, never black
const _ground = '#0B0308'; // contact shadow: dark enough to vanish on the dark canvas instead of glowing
const _pink = '#FFB3C7'; // rim light
const _id =
    'c'; // every icon is its own SVG document, so one id prefix is enough

/// Number → SVG text (no trailing ".0").
String _n(num v) {
  final d = v.toDouble();
  if (d == d.roundToDouble()) return d.toInt().toString();
  return double.parse(d.toStringAsFixed(3)).toString();
}

String _rr(num x, num y, num w, num h, num r) =>
    'M${_n(x + r)} ${_n(y)}h${_n(w - 2 * r)}a${_n(r)} ${_n(r)} 0 0 1 ${_n(r)} ${_n(r)}v${_n(h - 2 * r)}a${_n(r)} ${_n(r)} 0 0 1 ${_n(-r)} ${_n(r)}h${_n(2 * r - w)}'
    'a${_n(r)} ${_n(r)} 0 0 1 ${_n(-r)} ${_n(-r)}v${_n(2 * r - h)}a${_n(r)} ${_n(r)} 0 0 1 ${_n(r)} ${_n(-r)}Z';
String _circ(num cx, num cy, num r) =>
    'M${_n(cx - r)} ${_n(cy)}a${_n(r)} ${_n(r)} 0 1 0 ${_n(2 * r)} 0a${_n(r)} ${_n(r)} 0 1 0 ${_n(-2 * r)} 0Z';
String _star(num cx, num cy, num big, [num k = 0.24]) {
  final p = big * k;
  return 'M${_n(cx)} ${_n(cy - big)}Q${_n(cx + p)} ${_n(cy - p)} ${_n(cx + big)} ${_n(cy)}Q${_n(cx + p)} ${_n(cy + p)} ${_n(cx)} ${_n(cy + big)}'
      'Q${_n(cx - p)} ${_n(cy + p)} ${_n(cx - big)} ${_n(cy)}Q${_n(cx - p)} ${_n(cy - p)} ${_n(cx)} ${_n(cy - big)}Z';
}

const _heart =
    'M50 85C24 64 11 48 11 33C11 20 21 11 32 11C40 11 46 15 50 22C54 15 60 11 68 11C79 11 89 20 89 33C89 48 76 64 50 85Z';
const _crescent = 'M51 12A36 36 0 1 0 82.8 62.9A30 30 0 1 1 51 12Z';
final String _sunRays = List.generate(8, (i) {
  final a = (i * math.pi) / 4;
  String p(num r) =>
      '${(50 + math.sin(a) * r).toStringAsFixed(1)} ${(47 - math.cos(a) * r).toStringAsFixed(1)}';
  return 'M${p(30.5)}L${p(34.5)}';
}).join();

String _attrs(Map<String, Object?> a) => a.entries
    .where((e) => e.value != null)
    .map((e) => ' ${e.key}="${e.value is num ? _n(e.value as num) : e.value}"')
    .join();
String _path(String d, [Map<String, Object?> a = const {}]) =>
    '<path d="$d"${_attrs(a)}/>';
String _ellipse(
  num cx,
  num cy,
  num rx,
  num ry, [
  Map<String, Object?> a = const {},
]) =>
    '<ellipse cx="${_n(cx)}" cy="${_n(cy)}" rx="${_n(rx)}" ry="${_n(ry)}"${_attrs(a)}/>';
String _circle(num cx, num cy, num r, [Map<String, Object?> a = const {}]) =>
    '<circle cx="${_n(cx)}" cy="${_n(cy)}" r="${_n(r)}"${_attrs(a)}/>';
String _g(String body, [Map<String, Object?> a = const {}]) =>
    '<g${_attrs(a)}>$body</g>';

/// One lit volume: local colour and form shadow in one gradient, then details, rim light and edge highlight
/// inside its silhouette. `g`: r = rounded blob, x = upright cylinder, y = lying cylinder, d = flat face.
String _vol(
  String k,
  String d,
  String t, {
  String g = 'r',
  num rim = 4.5,
  num? puff,
  String children = '',
}) {
  final c = _t[t]!;
  final hi = c[0], mid = c[1], base = c[2], deep = c[3];
  final u = '$_id$k';
  final stops = g == 'x'
      ? [(0, base), (0.28, hi), (0.6, mid), (1, deep)]
      : [(0, hi), (0.36, mid), (0.76, base), (1, deep)];
  final s = stops
      .map((e) => '<stop offset="${_n(e.$1)}" stop-color="${e.$2}"/>')
      .join();
  final grad = g == 'r'
      ? '<radialGradient id="${u}f" cx="0.32" cy="0.24" r="0.95">$s</radialGradient>'
      : '<linearGradient id="${u}f" x1="0" y1="0" x2="${g == 'y' ? '0' : '1'}" y2="${g == 'x' ? '0' : '1'}">$s</linearGradient>';
  return '<g><defs>$grad<clipPath id="${u}c"><path d="$d"/></clipPath></defs>'
      '${_path(d, {'fill': 'url(#${u}f)', 'stroke': puff != null ? 'url(#${u}f)' : null, 'stroke-width': puff, 'stroke-linejoin': 'round'})}'
      '<g clip-path="url(#${u}c)">$children'
      '${rim != 0 ? _path(d, {'fill': 'url(#${_id}rim)', 'fill-opacity': 0.5, 'stroke': 'url(#${_id}rim)', 'stroke-width': rim * 0.7}) : ''}'
      '${_path(d, {'fill': 'none', 'stroke': 'url(#${_id}hl)', 'stroke-width': 2.4})}'
      '</g>'
      '${puff != null ? '' : _path(d, {'fill': 'none', 'stroke': deep, 'stroke-opacity': 0.28, 'stroke-width': 0.6})}'
      '</g>';
}

/// A round tube or rod along a path (one stroke per tone, each nudged toward the light).
String _tube(String d, String t, num w) {
  final c = _t[t]!;
  String o(num n) => 'translate(${_n(-w * n)} ${_n(-w * n)})';
  return _g(
    _path(d, {'stroke': c[3], 'stroke-width': w}) +
        _path(d, {
          'stroke': c[2],
          'stroke-width': w * 0.8,
          'transform': o(0.06),
        }) +
        _path(d, {
          'stroke': c[1],
          'stroke-width': w * 0.52,
          'transform': o(0.13),
        }) +
        _path(d, {
          'stroke': c[0],
          'stroke-width': w * 0.17,
          'transform': o(0.24),
        }),
    {'fill': 'none', 'stroke-linecap': 'round', 'stroke-linejoin': 'round'},
  );
}

String _shadow({num cx = 50, num y = 89, num rx = 28}) => _g(
  _ellipse(cx, y, rx * 1.2, 5.5, {'fill': 'url(#${_id}sh)', 'opacity': 0.55}) +
      _ellipse(cx, y, rx * 0.8, 3.2, {'fill': 'url(#${_id}sh)'}),
);

/// Soft matte sheen.
String _sheen(num cx, num cy, num rx, num ry, {num rot = -24, num o = 1}) =>
    _ellipse(cx, cy, rx, ry, {
      'fill': 'url(#${_id}gl)',
      'opacity': o,
      'transform': 'rotate(${_n(rot)} ${_n(cx)} ${_n(cy)})',
    });

/// Soft dark blob where two forms meet.
String _ao(num cx, num cy, num rx, num ry, {num o = 1}) =>
    _ellipse(cx, cy, rx, ry, {'fill': 'url(#${_id}ao)', 'opacity': o});

/// Small hard highlight for glossy parts.
String _spec(String d, {num w = 2.6, num o = 0.85}) => _path(d, {
  'fill': 'none',
  'stroke': '#FFFFFF',
  'stroke-opacity': o,
  'stroke-width': w,
  'stroke-linecap': 'round',
});

const _bars = [(10, 55, 'teal'), (38.5, 37, 'gold'), (67, 16, 'rasp')];

String _art(ClayIconName name) {
  final rasp = _t['rasp']!,
      gold = _t['gold']!,
      bone = _t['bone']!,
      burg = _t['burg']!,
      teal = _t['teal']!;
  final wood = _t['wood']!, moon = _t['moon']!;
  switch (name) {
    // A lightning bolt in the pain colour.
    case ClayIconName.bolt:
      return _shadow(rx: 15, y: 92) +
          _g(
            _vol(
                  'z',
                  'M58 8L25 52Q22 57 28 57H44.5L37.5 87Q37 92.5 41 88.5L75 47Q78 42 72 42H56L63 12Q63.5 5.5 58 8Z',
                  'rasp',
                  rim: 6,
                  puff: 5,
                  children:
                      _sheen(40, 34, 13, 20, rot: -34) +
                      _ao(64, 72, 22, 24, o: 0.55),
                ) +
                _spec('M38.5 47L52.5 26.5', w: 3, o: 0.8) +
                _circle(36.6, 51, 1.7, {'fill': '#FFFFFF', 'opacity': 0.8}),
            {'transform': 'rotate(4 50 50)'},
          );

    // A drop in the bleeding colour.
    case ClayIconName.drop:
      return _shadow(rx: 19, y: 92.5) +
          _vol(
            'd',
            'M50 9C50 9 21 43 21 62.5C21 79.5 34 91 50 91C66 91 79 79.5 79 62.5C79 43 50 9 50 9Z',
            'peach',
            rim: 7,
            children:
                _sheen(38, 52, 13, 20, rot: -26) +
                _ao(72, 82, 30, 26, o: 0.6) +
                _sheen(62, 70, 9, 6, rot: 30, o: 0.35),
          ) +
          _spec('M31 66C30.5 58 34 50.5 38.5 44.5', w: 3.4) +
          _circle(32.4, 72.6, 1.9, {'fill': '#FFFFFF', 'opacity': 0.8});

    // A two-part capsule, lying at an angle.
    case ClayIconName.pill:
      return _shadow(rx: 24, y: 90) +
          _g(
            _vol(
                  'a',
                  'M34 34H50V66H34A16 16 0 0 1 34 34Z',
                  'bone',
                  g: 'y',
                  rim: 0,
                  children: _path('M18 34H50V41H18Z', {
                    'fill': '#FFFFFF',
                    'opacity': 0.5,
                  }),
                ) +
                _vol(
                  'b',
                  'M50 34H66A16 16 0 0 1 66 66H50Z',
                  'teal',
                  g: 'y',
                  children: _path('M50 34H82V41H50Z', {
                    'fill': '#FFFFFF',
                    'opacity': 0.28,
                  }),
                ) +
                _path('M50 34.6V65.4', {
                  'stroke': teal[3],
                  'stroke-opacity': 0.55,
                  'stroke-width': 1.4,
                }) +
                _spec('M30 41.5H44', w: 2.6, o: 0.9) +
                _spec('M55 41.5H64', w: 2.4, o: 0.6),
            {'transform': 'rotate(-38 50 50)'},
          );

    // A chunky studio microphone, tipped in its cradle.
    case ClayIconName.record:
      final grille = [21, 29, 37]
          .map(
            (y) => _g(
              _path('M42 ${y}H59', {
                    'stroke': rasp[3],
                    'stroke-opacity': 0.6,
                    'stroke-width': 3.2,
                  }) +
                  _path('M42 ${_n(y + 1.9)}H59', {
                    'stroke': '#FFFFFF',
                    'stroke-opacity': 0.3,
                    'stroke-width': 1.1,
                  }),
              {'stroke-linecap': 'round'},
            ),
          )
          .join();
      return _shadow(rx: 26) +
          _vol(
            'b',
            'M27 80C27 73 73 73 73 80V83C73 90.5 27 90.5 27 83Z',
            'burg',
            g: 'x',
            children: _ellipse(50, 79, 21.5, 4, {
              'fill': '#FFFFFF',
              'opacity': 0.16,
            }),
          ) +
          _vol('s', _rr(45, 62, 10, 17, 2), 'gold', g: 'x', rim: 0) +
          _ao(50, 78.6, 9, 2.4) +
          _g(
            _tube('M27 35C27 58 38 66 50 66C62 66 73 58 73 35', 'gold', 5.6) +
                _vol(
                  'h',
                  'M34 27C34 4 66 4 66 27V41C66 64 34 64 34 41Z',
                  'rasp',
                  children:
                      _sheen(43, 24, 9, 15, rot: -14) +
                      grille +
                      _path('M30 45H70V51H30Z', {'fill': gold[1]}) +
                      _path('M30 45H46V51H30Z', {
                        'fill': gold[0],
                        'opacity': 0.7,
                      }) +
                      _path('M56 45H70V51H56Z', {
                        'fill': gold[3],
                        'opacity': 0.55,
                      }) +
                      _path('M30 51.6H70', {
                        'stroke': _ink,
                        'stroke-opacity': 0.3,
                        'stroke-width': 1.4,
                      }),
                ) +
                _spec('M39.4 21C40 16 42.6 13 46 11.8'),
            {'transform': 'rotate(10 50 66)'},
          );

    // Three rounded bars rising.
    case ClayIconName.prove:
      final out = StringBuffer(_shadow(rx: 40, y: 87));
      for (var i = 0; i < _bars.length; i++) {
        final (x, y, t) = _bars[i];
        out.write(
          _vol(
            'b$i',
            _rr(x, y, 23, 86 - y, 9),
            t,
            children:
                (i > 0
                    ? _ao(x - 3, 90, 13, (86 - _bars[i - 1].$2) * 0.95)
                    : '') +
                _sheen(x + 8, y + 10, 7, math.min(14, (86 - y) * 0.3), rot: 0) +
                _circle(x + 7.4, y + 7.2, 2, {
                  'fill': '#FFFFFF',
                  'opacity': 0.8,
                }),
          ),
        );
      }
      return out.toString();

    // A sheet of paper with lines and a round tick badge.
    case ClayIconName.reach:
      return _shadow(rx: 30, cx: 51) +
          _g(
            _path(
                  'M29 12H57L71 26V72Q71 80 63 80H29Q21 80 21 72V20Q21 12 29 12Z',
                  {'fill': bone[3], 'transform': 'translate(1.6 2.2)'},
                ) +
                _vol(
                  'p',
                  'M28 9H56L70 23V69Q70 77 62 77H28Q20 77 20 69V17Q20 9 28 9Z',
                  'bone',
                  g: 'd',
                  rim: 0,
                  children:
                      _path('M27 22H43', {
                        'stroke': rasp[1],
                        'stroke-width': 5,
                        'stroke-linecap': 'round',
                      }) +
                      _g(
                        _path('M27 34H62') +
                            _path('M27 44H62') +
                            _path('M27 54H50') +
                            _path('M27 64H42'),
                        {
                          'stroke': '#D2A9B4',
                          'stroke-width': 4.2,
                          'stroke-linecap': 'round',
                        },
                      ) +
                      _ao(62, 24, 12, 7, o: 0.5) +
                      _ao(67.5, 73, 22, 22, o: 0.75),
                ) +
                _path('M56 9V18Q56 23 61 23H70Z', {
                  'fill': bone[2],
                  'stroke': bone[3],
                  'stroke-width': 0.7,
                  'stroke-linejoin': 'round',
                }) +
                _path('M57 11V18Q57 22 61 22', {
                  'fill': 'none',
                  'stroke': '#FFFFFF',
                  'stroke-opacity': 0.9,
                  'stroke-width': 1.2,
                }),
            {'transform': 'rotate(-7 46 46)'},
          ) +
          _vol(
            't',
            _circ(68, 67, 17),
            'teal',
            children: _sheen(61, 59, 10, 7),
          ) +
          _path('M59.5 67.5L65.5 73.5L77 61', {
            'fill': 'none',
            'stroke': teal[3],
            'stroke-opacity': 0.55,
            'stroke-width': 5.4,
            'stroke-linecap': 'round',
            'stroke-linejoin': 'round',
            'transform': 'translate(0.9 1.3)',
          }) +
          _path('M59.5 67.5L65.5 73.5L77 61', {
            'fill': 'none',
            'stroke': '#FFFFFF',
            'stroke-width': 5.4,
            'stroke-linecap': 'round',
            'stroke-linejoin': 'round',
          });

    // A bell with a clapper, mid-ring.
    case ClayIconName.bell:
      return _shadow(rx: 27) +
          _g(
            _vol('c', _circ(53, 81.5, 7.6), 'rasp', rim: 3) +
                _vol('k', _circ(50, 14.5, 6.2), 'gold', rim: 0) +
                _vol(
                  'b',
                  'M50 16C35 16 29 29 29 44C29 57 26 63 17 69.5C12.5 73 14.5 79.5 20 79.5H80C85.5 79.5 87.5 73 83 69.5C74 63 71 57 71 44C71 29 65 16 50 16Z',
                  'gold',
                  children:
                      _ao(50, 18, 10, 4, o: 0.5) +
                      _sheen(40, 40, 10, 21, rot: -12) +
                      _path('M10 70.4H90V82H10Z', {
                        'fill': gold[0],
                        'opacity': 0.42,
                      }) +
                      _path('M16 70.2H84', {
                        'stroke': gold[3],
                        'stroke-opacity': 0.55,
                        'stroke-width': 1.5,
                      }) +
                      _path('M21 73.6H58', {
                        'stroke': '#FFFFFF',
                        'stroke-opacity': 0.75,
                        'stroke-width': 1.7,
                        'stroke-linecap': 'round',
                      }),
                ) +
                _spec('M36 43C36.4 34.5 39.4 28 44.6 24.8'),
            {'transform': 'rotate(-10 50 50)'},
          );

    // A tear-off calendar block with one day marked.
    case ClayIconName.calendar:
      final cells =
          [
            25,
            38.5,
            52,
            65.5,
          ].map((x) => _path(_rr(x, 47, 9.5, 9.5, 3))).join() +
          [25, 38.5, 65.5].map((x) => _path(_rr(x, 62, 9.5, 9.5, 3))).join();
      final rings = [35, 65]
          .map(
            (x) => _g(
              _ellipse(x, 27, 5, 3.4, {'fill': rasp[3]}) +
                  _vol(
                    'r$x',
                    _rr(x - 3.6, 12, 7.2, 16, 3.6),
                    'gold',
                    g: 'x',
                    rim: 0,
                  ),
            ),
          )
          .join();
      return _shadow(rx: 32, y: 90) +
          _path(_rr(17, 28, 66, 60, 12), {'fill': bone[3]}) +
          _path('M22 82.5H78', {
            'stroke': '#FFFFFF',
            'stroke-opacity': 0.5,
            'stroke-width': 1,
          }) +
          _vol(
            'f',
            _rr(17, 20, 66, 62, 12),
            'bone',
            g: 'd',
            rim: 0,
            children:
                _calendarHeadDefs(rasp) +
                _path('M10 14H90V41H10Z', {'fill': 'url(#${_id}hd)'}) +
                _path('M17 23.5C30 20.5 44 21 58 21.5', {
                  'fill': 'none',
                  'stroke': '#FFFFFF',
                  'stroke-opacity': 0.35,
                  'stroke-width': 2.4,
                  'stroke-linecap': 'round',
                }) +
                _path('M10 42.2H90', {
                  'stroke': _ink,
                  'stroke-opacity': 0.22,
                  'stroke-width': 2.4,
                }) +
                _g(cells, {'fill': '#E2C3CB'}),
          ) +
          _vol(
            'd',
            _circ(56.7, 66.7, 8.2),
            'rasp',
            rim: 3,
            children: _sheen(54, 63.5, 5, 3.4),
          ) +
          rings;

    // A padlock.
    case ClayIconName.lock:
      const keyhole =
          'M50 53.5A7 7 0 0 1 54 66.3L56 76Q50 78.6 44 76L46 66.3A7 7 0 0 1 50 53.5Z';
      return _shadow(rx: 30, y: 90) +
          _tube('M33 50V34C33 12 67 12 67 34V50', 'gold', 9.5) +
          _ao(50, 43, 26, 5, o: 0.7) +
          _vol(
            'b',
            _rr(19, 42, 62, 46, 15),
            'rasp',
            children:
                _sheen(37, 56, 18, 12) +
                _path(keyhole, {
                  'fill': rasp[0],
                  'opacity': 0.55,
                  'transform': 'translate(1.3 1.5)',
                }) +
                _path(keyhole, {'fill': burg[3]}),
          ) +
          _spec('M27.5 57C27.8 51.5 30.5 48.6 35.5 48.2');

    // A puffy heart.
    case ClayIconName.heart:
      return _shadow(rx: 17, y: 91) +
          _g(
            _vol(
                  'h',
                  _heart,
                  'rasp',
                  rim: 7,
                  children:
                      _sheen(33, 32, 19, 14, rot: -32) +
                      _ao(50, 19, 7, 11, o: 0.45) +
                      _ao(79, 75, 36, 36, o: 0.7) +
                      _sheen(68, 26, 10, 6, rot: 24, o: 0.4),
                ) +
                _spec('M21.5 35C21 27 25.5 21.5 32 20.4', w: 3.4) +
                _circle(21.8, 42.4, 1.9, {'fill': '#FFFFFF', 'opacity': 0.8}),
            {'transform': 'rotate(-7 50 50)'},
          );

    // A short fat pencil, writing.
    case ClayIconName.pencil:
      return _shadow(rx: 25, cx: 47, y: 90) +
          _path('M20 86.5q7 -5.5 13 0t13 0', {
            'fill': 'none',
            'stroke': rasp[1],
            'stroke-width': 3.4,
            'stroke-linecap': 'round',
          }) +
          _g(
            _vol(
                  'e',
                  'M74 38H80Q88 38 88 46V54Q88 62 80 62H74Z',
                  'peach',
                  g: 'y',
                ) +
                _vol(
                  'w',
                  'M33 38L15 46.4Q10 50 15 53.6L33 62Z',
                  'wood',
                  g: 'y',
                  rim: 0,
                  children:
                      _path('M21.5 40V60L8 60V40Z', {'fill': burg[2]}) +
                      _path('M21.5 43.4L14 46.6', {
                        'stroke': '#FFFFFF',
                        'stroke-opacity': 0.4,
                        'stroke-width': 1.6,
                        'stroke-linecap': 'round',
                      }),
                ) +
                _vol(
                  'b',
                  _rr(32, 38, 36, 24, 1.5),
                  'gold',
                  g: 'y',
                  children:
                      _path('M30 38H70V45.6H30Z', {
                        'fill': '#FFFFFF',
                        'opacity': 0.3,
                      }) +
                      _path('M30 54.6H70V62H30Z', {
                        'fill': gold[3],
                        'opacity': 0.5,
                      }) +
                      _path('M32 38q3.4 4 0 8t0 8t0 8', {
                        'fill': 'none',
                        'stroke': wood[3],
                        'stroke-opacity': 0.5,
                        'stroke-width': 1.6,
                      }),
                ) +
                _vol(
                  'f',
                  _rr(66, 37, 9.5, 26, 2),
                  'bone',
                  g: 'y',
                  rim: 0,
                  children: _path('M69 37V63M72.6 37V63', {
                    'stroke': bone[3],
                    'stroke-width': 1.3,
                  }),
                ),
            {'transform': 'translate(3 6) rotate(-45 50 50)'},
          );

    // A four-point star with a small companion.
    case ClayIconName.sparkle:
      return _shadow(rx: 18, cx: 45, y: 92) +
          _vol(
            's',
            _star(45, 51, 34, 0.29),
            'gold',
            puff: 4,
            rim: 6,
            children:
                _path('M45 51L45 12L10 51Z', {
                  'fill': '#FFFFFF',
                  'opacity': 0.3,
                }) +
                _path('M45 51L45 90L80 51Z', {
                  'fill': gold[3],
                  'opacity': 0.3,
                }) +
                _sheen(40, 45, 13, 10),
          ) +
          _circle(39.5, 44, 2.6, {'fill': '#FFFFFF', 'opacity': 0.9}) +
          _vol(
            'c',
            _star(80, 19, 13, 0.29),
            'rasp',
            puff: 2.4,
            rim: 3,
            children: _path('M80 19V4L66 19Z', {
              'fill': '#FFFFFF',
              'opacity': 0.3,
            }),
          ) +
          _vol('m', _star(84, 76, 6.5, 0.29), 'peach', puff: 1.6, rim: 2);

    // A stethoscope.
    case ClayIconName.doctor:
      return _shadow(rx: 30, cx: 54, y: 91) +
          _tube(
            'M42 52C42 74 46 84.5 60 84.5C72 84.5 77 76 77 60',
            'rasp',
            8.4,
          ) +
          _tube('M27.5 18C22 37 28 50 42 52.5C56 50 62 37 56.5 18', 'gold', 6) +
          _vol('j', _circ(42, 53.5, 5.8), 'gold', rim: 2) +
          _vol('l', _circ(28.4, 14.6, 6.2), 'burg', rim: 2.6) +
          _vol('r', _circ(55.6, 14.6, 6.2), 'burg', rim: 2.6) +
          _ao(78.6, 50.4, 17, 17, o: 0.5) +
          _vol('o', _circ(77, 47.5, 15.5), 'gold') +
          _ao(77.6, 48.4, 11.6, 11.6, o: 0.5) +
          _vol(
            'i',
            _circ(77, 47.5, 10),
            'bone',
            rim: 0,
            children: _sheen(74, 44, 6.5, 4.4),
          ) +
          _spec('M65.6 44C66.6 39.6 69.4 36.6 73.4 35.4', w: 2, o: 0.8);

    // A crescent moon with two small stars.
    case ClayIconName.moon:
      return _shadow(rx: 22, cx: 46, y: 92) +
          _g(
            _vol(
              'm',
              _crescent,
              'moon',
              puff: 3.4,
              rim: 3,
              children:
                  _sheen(30, 34, 13, 18, rot: 20) +
                  _g(
                    _ellipse(27, 56, 5.4, 4.6) +
                        _ellipse(40, 72, 4, 3.2) +
                        _ellipse(34, 24.5, 3, 2.6),
                    {'fill': moon[3], 'opacity': 0.36},
                  ) +
                  _g(
                    _path('M24.4 61.4Q28.6 63 32 59') +
                        _path('M37.4 75.2Q41 76.6 43.6 73.6'),
                    {
                      'fill': 'none',
                      'stroke': '#FFFFFF',
                      'stroke-opacity': 0.6,
                      'stroke-width': 1.1,
                      'stroke-linecap': 'round',
                    },
                  ),
            ),
            {'transform': 'rotate(-12 50 48)'},
          ) +
          _vol('a', _star(69, 33, 8.5, 0.29), 'gold', puff: 1.8, rim: 2) +
          _vol('b', _star(82, 52, 5, 0.29), 'rasp', puff: 1.4, rim: 0);

    // A sun with stubby rays.
    case ClayIconName.sun:
      return _shadow(rx: 22, y: 93) +
          _tube(_sunRays, 'peach', 10) +
          _vol(
            'd',
            _circ(50, 47, 22.5),
            'gold',
            rim: 5.5,
            children: _sheen(42, 38, 13, 9.5),
          ) +
          _spec('M33.6 44.5C34.2 37.6 38 33 44 31.4', w: 3);
  }
}

String _calendarHeadDefs(List<String> rasp) =>
    '<defs><linearGradient id="${_id}hd" x1="0" y1="0" x2="1" y2="1">'
    '<stop offset="0" stop-color="${rasp[1]}"/><stop offset="1" stop-color="${rasp[3]}"/></linearGradient></defs>';

const _sharedDefs =
    '<defs>'
    '<radialGradient id="${_id}sh" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="$_ground" stop-opacity="0.36"/>'
    '<stop offset="0.55" stop-color="$_ground" stop-opacity="0.13"/><stop offset="1" stop-color="$_ground" stop-opacity="0"/></radialGradient>'
    '<radialGradient id="${_id}ao" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="$_ink" stop-opacity="0.5"/>'
    '<stop offset="1" stop-color="$_ink" stop-opacity="0"/></radialGradient>'
    '<radialGradient id="${_id}gl" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0.55"/>'
    '<stop offset="0.55" stop-color="#FFFFFF" stop-opacity="0.14"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></radialGradient>'
    '<linearGradient id="${_id}rim" x1="0.3" y1="0.3" x2="0.95" y2="0.95"><stop offset="0.4" stop-color="$_pink" stop-opacity="0"/>'
    '<stop offset="1" stop-color="$_pink" stop-opacity="0.85"/></linearGradient>'
    '<linearGradient id="${_id}hl" x1="0.08" y1="0.04" x2="0.6" y2="0.66"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0.7"/>'
    '<stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>'
    '</defs>';

final Map<ClayIconName, String> _svgCache = {};

/// The full SVG document for an icon (memoised).
String claySvg(ClayIconName name) => _svgCache[name] ??=
    '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">$_sharedDefs${_art(name)}</svg>';

/// A small soft-3D illustration. Decorative: always hidden from screen readers, so pair it with a word.
class ClayIcon extends StatelessWidget {
  const ClayIcon(this.name, {super.key, this.size = 64});
  final ClayIconName name;
  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: SvgPicture.string(
          claySvg(name),
          width: size,
          height: size,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}
