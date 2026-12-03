// The pictures she can share as her record grows (the owner's chosen cards, 2 Dec 2026). Each level of days
// recorded unlocks a new design:
//   3 days  outline · 5 days  soft grey · 7 days  neutral panel · 14 days  ink · 28 days  stamp · 60 days  Wren
//   · 90 days  raspberry
// (3 and 5 days were added on 3 Dec 2026 so the first celebrations have a picture too; the owner has not seen
// those two designs yet.)
// Every design is a 1080 × 1350 card with "Zeeba Health" top-left, the number of days very big, and the app's
// line at the bottom.
//
// Privacy: what is on a card, and what never is. On it: the count of days she has recorded, and the brand.
// Never: a pain number, a symptom, a condition, a date, her name. It says she keeps a record, nothing about
// what is in it. Which designs are unlocked is worked out from the count each time (nothing new is stored or
// sent), the picture is made on this phone, and it goes nowhere unless she picks somewhere in the share sheet.
//
// Drawn straight onto a canvas (no widget tree), so a card can be made while the celebration is on screen and
// looks the same on every phone.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../styles/tokens.dart';
import 'local_files.dart';

const _w = 1080.0, _h = 1350.0, _pad = 84.0;
const _wrenAsset = 'assets/wren/wren-knitted.png';

/// Wren's own knit colour, for the 90-day card (the deepest step of the pain ramp's raspberry).
const _raspberry = Color(0xFF93103A);
const _raspberryPale = Color(0xFFF9D3DE);

/// The designs, in the order they unlock. Saved nowhere: never rename for storage reasons, but the order is the
/// order she earns them in.
enum MilestoneCardStyle { outline, soft, neutral, ink, stamp, wren, raspberry }

/// Each design and the number of recorded days that unlocks it.
const milestoneCardLevels = <({MilestoneCardStyle style, int days})>[
  (style: MilestoneCardStyle.outline, days: 3),
  (style: MilestoneCardStyle.soft, days: 5),
  (style: MilestoneCardStyle.neutral, days: 7),
  (style: MilestoneCardStyle.ink, days: 14),
  (style: MilestoneCardStyle.stamp, days: 28),
  (style: MilestoneCardStyle.wren, days: 60),
  (style: MilestoneCardStyle.raspberry, days: 90),
];

/// The designs a record of [days] days has unlocked, oldest first.
List<MilestoneCardStyle> unlockedCardStyles(int days) => [
  for (final l in milestoneCardLevels)
    if (days >= l.days) l.style,
];

/// The newest design a record of [days] days has unlocked, or null below the first level.
MilestoneCardStyle? newestCardStyle(int days) =>
    unlockedCardStyles(days).lastOrNull;

/// The words on the card (translated by the caller, so this file needs no localisation set up).
class MilestoneCardText {
  const MilestoneCardText({
    required this.brand,
    required this.days,
    required this.label,
    required this.tagline,
    this.stampTop = 'ON THE RECORD',
    this.stampLabel = 'dated days',
  });

  /// "Zeeba Health"
  final String brand;
  final int days;

  /// "days on my record"
  final String label;

  /// "Your symptoms, on the record."
  final String tagline;

  /// The stamp design's own two lines.
  final String stampTop;
  final String stampLabel;
}

/// Tests only: swaps the font family, so a test can draw the card with a real font (a test otherwise draws
/// every letter as a block).
@visibleForTesting
String? Function(String? family)? milestoneCardFont;

TextPainter _text(
  String s,
  TextStyle style, {
  double maxWidth = _w - 2 * _pad,
  TextAlign align = TextAlign.left,
}) => TextPainter(
  text: TextSpan(
    text: s,
    style: milestoneCardFont == null
        ? style
        : style.copyWith(fontFamily: milestoneCardFont!(style.fontFamily)),
  ),
  textDirection: TextDirection.ltr,
  textAlign: align,
)..layout(maxWidth: maxWidth);

/// The number, at [size] or smaller so it fits [room] wide (a four-digit count still fits).
TextPainter _number(int days, double size, double room, Color color) {
  TextPainter at(double s) => _text(
    '$days',
    ZFont.roundedBold.copyWith(
      fontSize: s,
      color: color,
      height: 1,
      letterSpacing: -0.03 * s,
    ),
    maxWidth: double.infinity,
  );
  final first = at(size);
  return first.width <= room ? first : at(size * room / first.width);
}

Future<ui.Image?> _loadWren(int width) async {
  try {
    final data = await rootBundle.load(_wrenAsset);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: width,
    );
    return (await codec.getNextFrame()).image;
  } catch (_) {
    return null; // the card still reads without the picture
  }
}

void _brand(Canvas canvas, MilestoneCardText t, Color color, {ui.Image? wren}) {
  const mark = 132.0;
  if (wren != null) {
    paintImage(
      canvas: canvas,
      rect: const Rect.fromLTWH(_pad, _pad, mark, mark),
      image: wren,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
  final brand = _text(
    t.brand,
    ZFont.semibold.copyWith(fontSize: 52, color: color, height: 1.1),
  );
  brand.paint(
    canvas,
    Offset(
      _pad + (wren != null ? mark + 28 : 0),
      _pad + (mark - brand.height) / 2,
    ),
  );
}

void _tagline(Canvas canvas, MilestoneCardText t, Color color) {
  final tagline = _text(
    t.tagline.replaceAll('\n', ' '),
    ZFont.medium.copyWith(fontSize: 46, color: color, height: 1.25),
  );
  tagline.paint(canvas, Offset(_pad, _h - _pad - tagline.height));
}

const _panel = Rect.fromLTWH(_pad, 300, _w - 2 * _pad, 760);

/// A rounded panel with the number and its label centred in it (the outline, soft, neutral and raspberry
/// designs). With [outline] the panel is a drawn edge, not a fill.
void _panelCard(
  Canvas canvas,
  MilestoneCardText t, {
  required Color fill,
  required Color number,
  required Color label,
  bool outline = false,
}) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(_panel, const Radius.circular(72)),
    outline
        ? (Paint()
            ..color = fill
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6)
        : (Paint()..color = fill),
  );
  final room = _panel.width - 120;
  final n = _number(t.days, 420, room, number);
  final l = _text(
    t.label,
    ZFont.semibold.copyWith(fontSize: 64, color: label, height: 1.15),
    maxWidth: room,
    align: TextAlign.center,
  );
  const gap = 28.0;
  final top = _panel.top + (_panel.height - (n.height + gap + l.height)) / 2;
  n.paint(canvas, Offset((_w - n.width) / 2, top));
  l.paint(canvas, Offset((_w - l.width) / 2, top + n.height + gap));
}

/// The number and its label, left-aligned from [top] (the ink and Wren designs).
void _leftBlock(
  Canvas canvas,
  MilestoneCardText t, {
  required double top,
  required double size,
  required double labelSize,
  required Color color,
}) {
  final n = _number(t.days, size, _w - 2 * _pad, color);
  final l = _text(
    t.label,
    ZFont.semibold.copyWith(fontSize: labelSize, color: color, height: 1.15),
  );
  n.paint(canvas, Offset(_pad, top));
  l.paint(canvas, Offset(_pad, top + n.height + 12));
}

void _fill(Canvas canvas, Color color) =>
    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), Paint()..color = color);

Future<void> _draw(
  Canvas canvas,
  MilestoneCardText t,
  MilestoneCardStyle style,
) async {
  switch (style) {
    case MilestoneCardStyle.outline:
      final wren = await _loadWren(264);
      _fill(canvas, ZColors.canvas);
      _brand(canvas, t, ZColors.ink, wren: wren);
      _panelCard(
        canvas,
        t,
        fill: ZColors.ink,
        number: ZColors.ink,
        label: ZColors.ink,
        outline: true,
      );
      _tagline(canvas, t, ZColors.ink2);
      wren?.dispose();

    case MilestoneCardStyle.soft:
      final wren = await _loadWren(264);
      _fill(canvas, ZColors.sunken);
      _brand(canvas, t, ZColors.ink, wren: wren);
      _panelCard(
        canvas,
        t,
        fill: ZColors.white,
        number: ZColors.ink,
        label: ZColors.ink,
      );
      _tagline(canvas, t, ZColors.ink2);
      wren?.dispose();

    case MilestoneCardStyle.neutral:
      final wren = await _loadWren(264);
      _fill(canvas, ZColors.canvas);
      _brand(canvas, t, ZColors.ink, wren: wren);
      _panelCard(
        canvas,
        t,
        fill: ZColors.sunken,
        number: ZColors.ink,
        label: ZColors.ink,
      );
      _tagline(canvas, t, ZColors.ink2);
      wren?.dispose();

    case MilestoneCardStyle.ink:
      final wren = await _loadWren(264);
      _fill(canvas, ZColors.ink);
      _brand(canvas, t, ZColors.white, wren: wren);
      _leftBlock(
        canvas,
        t,
        top: 330,
        size: 520,
        labelSize: 72,
        color: ZColors.white,
      );
      canvas.drawRect(
        const Rect.fromLTWH(_pad, _h - 232, _w - 2 * _pad, 2),
        Paint()..color = ZColors.accentPressed,
      );
      _tagline(canvas, t, const Color(0xFFB4B4B4));
      wren?.dispose();

    case MilestoneCardStyle.stamp:
      final wren = await _loadWren(264);
      _fill(canvas, ZColors.canvas);
      _brand(canvas, t, ZColors.ink, wren: wren);
      const centre = Offset(_w / 2, 690);
      final line = Paint()
        ..color = ZColors.ink
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(centre, 395, line..strokeWidth = 10);
      canvas.drawCircle(centre, 372, line..strokeWidth = 3);
      final top = _text(
        t.stampTop,
        ZFont.semibold.copyWith(
          fontSize: 40,
          color: ZColors.ink,
          letterSpacing: 9,
          height: 1.1,
        ),
        maxWidth: 560,
        align: TextAlign.center,
      );
      final n = _number(t.days, 380, 600, ZColors.ink);
      final l = _text(
        t.stampLabel,
        ZFont.semibold.copyWith(fontSize: 52, color: ZColors.ink, height: 1.1),
        maxWidth: 560,
        align: TextAlign.center,
      );
      const gap = 10.0;
      var y = centre.dy - (top.height + gap + n.height + gap + l.height) / 2;
      top.paint(canvas, Offset((_w - top.width) / 2, y));
      y += top.height + gap;
      n.paint(canvas, Offset((_w - n.width) / 2, y));
      y += n.height + gap;
      l.paint(canvas, Offset((_w - l.width) / 2, y));
      _tagline(canvas, t, ZColors.ink2);
      wren?.dispose();

    case MilestoneCardStyle.wren:
      // Wren is the picture here, so the name stands alone at the top.
      final wren = await _loadWren(1040);
      _fill(canvas, ZColors.canvas);
      _brand(canvas, t, ZColors.ink);
      if (wren != null) {
        paintImage(
          canvas: canvas,
          rect: const Rect.fromLTWH(_w - 40 - 480, 190, 480, 480),
          image: wren,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        );
      }
      _leftBlock(
        canvas,
        t,
        top: 680,
        size: 330,
        labelSize: 64,
        color: ZColors.ink,
      );
      _tagline(canvas, t, ZColors.ink2);
      wren?.dispose();

    case MilestoneCardStyle.raspberry:
      final wren = await _loadWren(264);
      _fill(canvas, _raspberry);
      _brand(canvas, t, ZColors.white, wren: wren);
      _panelCard(
        canvas,
        t,
        fill: ZColors.white,
        number: _raspberry,
        label: ZColors.ink,
      );
      _tagline(canvas, t, _raspberryPale);
      wren?.dispose();
  }
}

/// The card as PNG bytes. [width] is the picture's width in pixels: 1080 to share, smaller for a preview
/// (the height follows, 4:5).
Future<Uint8List> renderMilestoneCard(
  MilestoneCardText t, {
  MilestoneCardStyle style = MilestoneCardStyle.neutral,
  int width = 1080,
}) async {
  final scale = math.max(0.1, width / _w);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, _w * scale, _h * scale))
    ..scale(scale);
  await _draw(canvas, t, style);
  final image = await recorder.endRecording().toImage(
    (_w * scale).round(),
    (_h * scale).round(),
  );
  try {
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    if (png == null) throw StateError('card unavailable');
    return png.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

// Not deleted as soon as the share sheet closes (an AirDrop or "Save to Photos" may still be reading it): the
// previous picture is removed the next time one is made, as the shared PDF is.
String? _lastCardPath;

/// Behind a class so the screens never call the share plugin directly and tests can swap in a fake.
class MilestoneSharer {
  const MilestoneSharer();

  /// Sharing a picture needs the phone's share sheet.
  bool get available => !kIsWeb;

  /// A small copy of the card to show in the app, or null when it cannot be made.
  Future<Uint8List?> preview(
    MilestoneCardText text,
    MilestoneCardStyle style, {
    int width = 432,
  }) async {
    try {
      return await renderMilestoneCard(text, style: style, width: width);
    } catch (_) {
      return null;
    }
  }

  /// Makes the card and opens the share sheet with it. Throws when the card or the sheet is not available.
  Future<void> share(
    MilestoneCardText text, {
    MilestoneCardStyle style = MilestoneCardStyle.neutral,
    required String message,
    Rect? sharePositionOrigin,
  }) async {
    final bytes = await renderMilestoneCard(text, style: style);
    final last = _lastCardPath;
    _lastCardPath = null;
    if (last != null) await deleteFileQuietly(last);
    final path = await writeTempFile(
      bytes,
      'zeeba-health-${text.days}-days.png',
    );
    if (path == null) throw StateError('card unavailable');
    _lastCardPath = path;
    final res = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: 'image/png')],
        text: message,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    if (res.status == ShareResultStatus.unavailable) {
      throw StateError('sharing unavailable');
    }
  }
}
