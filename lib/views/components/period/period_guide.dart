// "How to use" for the period tracker (15 Dec 2026), drawn with the flow_showcase package in the same look as the
// first-run tour (guide/tour_overlay.dart): a spotlight on one part of the page at a time and a card that says
// what it does. Plays by itself once, the first time the tracker is open and switched on, and again from the
// "?" beside the title. Only the parts on screen get a step: no ring and no cycles before her first period.
// It explains the buttons and what is drawn. It says nothing about what comes next in her cycle (owner, 12 Dec
// 2026: no predictions).
import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flow_showcase/flow_showcase.dart';
import 'package:flutter/widgets.dart';

import '../../../styles/tokens.dart';
import '../guide/tour_overlay.dart';

/// What the guide points at. PeriodTracker puts each key on one widget.
class PeriodGuideTargets {
  final ring = GlobalKey(debugLabel: 'period-guide:ring');
  final today = GlobalKey(debugLabel: 'period-guide:today');
  final calendar = GlobalKey(debugLabel: 'period-guide:calendar');
  final cycle = GlobalKey(debugLabel: 'period-guide:cycle');
}

/// One run of the guide.
class PeriodGuide {
  PeriodGuide({
    required this.targets,
    required this.wheel,
    required this.todayLogged,
    required this.onEnd,
  });

  final PeriodGuideTargets targets;

  /// The wheel she can slide is showing (not the still ring of a long gap).
  final bool wheel;
  final bool todayLogged;
  final VoidCallback onEnd;

  AppTour? _tour;

  void start(BuildContext context) {
    FlowShowcaseStep step(GlobalKey key, String name) => FlowShowcaseStep(
      key: key,
      // "guide_wheel" and "guide_ring" share a title: it is the same place on the page.
      title: 'period.guide_${name == 'ring' ? 'wheel' : name}_title'.tr(),
      content: 'period.guide_$name'.tr(),
    );
    final steps = [
      step(targets.ring, wheel ? 'wheel' : 'ring'),
      step(targets.today, todayLogged ? 'flow' : 'today'),
      step(targets.calendar, 'days'),
      step(targets.cycle, 'cycles'),
    ].where((s) => s.key.currentContext != null).toList();
    final tour = _tour = AppTour(
      steps: steps,
      prepare: (i) => _reveal(context, steps[i].key),
      wren: (_) => true,
      onComplete: () {
        _tour = null;
        onEnd();
      },
      style: tourStyle(context, skipLabel: 'period.guide_skip'.tr()),
    );
    tour.show(context);
  }

  /// She pressed Back: close the guide, stay on the page.
  void close() => _tour?.skip();

  /// The page is going away: take the card with it.
  void dispose() {
    _tour?.dispose();
    _tour = null;
  }

  /// Scrolls the part into view with room for its card. The card sits under a part whose top is in the upper half
  /// of the screen and over one in the lower half, and flow_showcase does not move it if it runs off the edge.
  static Future<bool> _reveal(BuildContext page, GlobalKey key) async {
    final target = key.currentContext;
    if (target == null || !page.mounted) return false;
    final scroll = Scrollable.maybeOf(target);
    final box = target.findRenderObject();
    final port = scroll?.context.findRenderObject();
    if (scroll == null || box is! RenderBox || port is! RenderBox) return false;
    final screen = MediaQuery.sizeOf(page);
    final still = MediaQuery.disableAnimationsOf(page);
    // Title, the lines, the buttons: the words take more lines on a narrow phone and with large text.
    final card =
        (screen.width < 360
            ? 350
            : screen.width < 400
            ? 310
            : 280) *
        (MediaQuery.textScalerOf(page).scale(16) / 16);
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final view = port.localToGlobal(Offset.zero) & port.size;
    final top = view.top + 52; // clear of the small title bar
    final fits = rect.top < screen.height / 2
        ? rect.top >= top && rect.bottom + card <= screen.height
        : rect.top - card >= view.top && rect.bottom <= view.bottom - 24;
    if (!fits) {
      final wanted = math.min(top, screen.height - card - rect.height);
      final position = scroll.position;
      final to = (position.pixels + rect.top - wanted).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (still) {
        position.jumpTo(to);
      } else {
        await position.animateTo(
          to,
          duration: ZMotion.base,
          curve: Curves.easeInOutCubic,
        );
      }
      await WidgetsBinding.instance.endOfFrame;
    }
    return page.mounted && key.currentContext != null;
  }
}
