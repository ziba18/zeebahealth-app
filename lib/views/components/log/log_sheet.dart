// The log pages: the ONE place a day's entry is made (18 Dec 2026, owner: "I hate the bleeding log and today log …
// reconstruct the whole thing"). Every way in opens them: the + in the bar, Today's button, a day in Records, the
// period tracker, the home-screen widget. Mounted once in the tabs shell; they open whenever CaptureBloc says so.
//
// THEY ARE JUNO'S PAGES, COPIED. The owner, 18 Dec 2026, of the versions before this one (a sheet, then one long
// page drawn by ChatGPT and Lovable): "It still looks like shit and AI slop. It doesn't look like any of the real
// apps that I told you to copy … make it exactly like the apps I told you." She installed Juno on her Mac that
// night and handed it over: "click through the pages, see how they log … exactly copy the same feel in UI and
// UX." So this file is Juno 3.16.1's "Log a symptom", walked and measured in the app itself (nothing was saved
// in her account). Juno on a Mac is the phone app shown at 77% of its size, so every size here is the Mac
// measurement divided by 0.77. Do not restyle a part from imagination: open Juno, then change it.
//
// What is Juno's, part by part:
//   - It is a whole page that comes UP over the screen and covers the tab bar. Its pages follow each other
//     sideways. (`ZSheet(page: true, bare: true)` and the switcher in [_Frame].)
//   - Every page has the same frame: a round grey back button (44; none on the first page), the title in bold
//     26, "2 of 4" in grey under it, a round grey close button at the right, and ONE wide pill button pinned at
//     the bottom (56 high, black; grey with white words while it cannot be pressed, and then its words say
//     what it is waiting for). 16 at the sides.
//   - Page 1, what to log: a small grey label in capitals, then one grey card per thing (76 high, 20 corners,
//     8 apart): a white tile with a picture (56), its name in semibold 18, a circle at the end. A ticked card
//     has a 2 pt ring and its circle is filled with a tick.
//   - Page 2, how strong: one grey card per ticked thing (26 corners, 16 inside): a white tile (44) and the
//     name, two centred lines, then a pill-shaped track with a dot at each number and a white knob
//     (kit/pain_slider.dart, the `dots` look).
//   - Page 3, when: the card holds a WHITE block of rows 58 high, a line icon and a name at the start; the day
//     is a grey pill at the end of its row (black while its chooser is open), an answer still to give is
//     "Add" and an arrow. The chooser is a small sheet from the bottom with a round close button.
//   - Page 4, anything to add: the card holds a WHITE box 140 high to write in, and a round white button (44)
//     at the card's top right.
//   - Closing with something entered asks in a small sheet from the bottom: a tile with a cross, a bold
//     question, one grey line, and two pills side by side, "Keep editing" in grey and "Discard" in black.
//
// What is NOT Juno's, and why:
//   - Its pictures and its words. Another app's artwork and wording are never copied: the tiles hold this
//     app's own clay pictures (kit/clay_icon.dart) and every sentence is ours.
//   - Its orange. A ticked card's ring and tick are black: in this app colour is for her data only (the pain
//     number, bleeding), the look the owner approved on 23 Nov.
//   - Its search box, its "+ Group" and the three dots on each card. Juno lists dozens of symptoms that she
//     can add to; this app logs three things. Under them are the longer forms (a medicine, an appointment, a
//     test or result), each a card with an arrow: they are records of their own with a page of their own.
//   - The label over the first cards is the day ("THURSDAY 24 SEPTEMBER"), where Juno names a group
//     ("SYMPTOMS"): which day this is must never be in doubt.
//   - Its word for the number ("Moderate") and its start at 5. The scale has words at its two ends only, and
//     nothing is chosen until she chooses: a guess must not go into a record a doctor will read. The button
//     waits for a number once she has ticked Pain.
//   - Time of day and a timed duration. They would be new kinds of data (consent wording first). The second
//     row of page 3 is "How long", in her own words, which a saved note already has.
//   - The camera and photo buttons. The app keeps no pictures. The round button on the note's card is the mic,
//     where the phone can turn speech into words.
//   - Bleeding has no 0 to 10. Its card asks how heavy, with the four answers Clue offers for a period
//     (spotting, light, medium, heavy), and none of them has to be chosen.
//   - "Where is it?" opens the body picture the owner approved on 23 Nov, in a small sheet, as Juno's own
//     "Body location" does.
//   - A page with nothing to ask is left out (a note alone has nothing to rate), so the count can be "2 of 3".
//
// Logic: blocs/log_bloc.dart. Nothing about WHAT is saved changed: the same `symptom` and `period_day` records.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use (cupertino_ui is not a direct dependency yet; same widget as the kit uses)
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../blocs/log_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../capture/capture_text_box.dart';
import '../capture/waveform.dart';
import '../capture/zone_editor.dart';
import '../kit/kit.dart';

/// Juno's page margin.
const _side = 16.0;

/// The round back and close buttons sit a little closer to the edge than the page's content.
const _buttonSide = 12.0;

class LogSheet extends StatefulWidget {
  const LogSheet({super.key, required this.onMore});

  /// She chose one of the longer forms under "Something else". Called once these pages have saved what she had
  /// entered (or closed, with nothing entered), with the day they were for.
  final void Function(RecordKind kind, String day) onMore;

  @override
  State<LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends State<LogSheet> {
  // A new session per open, decided during build so stale state never flashes.
  int _session = 0;
  bool _wasOpen = false;
  CaptureOptions _frozen = const CaptureOptions();

  @override
  Widget build(BuildContext context) {
    final open = context.select((CaptureBloc b) => b.open);
    if (open && !_wasOpen) {
      _session += 1;
      _frozen = context.read<CaptureBloc>().options;
    }
    _wasOpen = open;
    if (_session == 0) return const SizedBox.shrink();
    final options = _frozen;
    return KeyedSubtree(
      key: ValueKey(_session),
      child: ChangeNotifierProvider(
        create: (_) => locator<LogBloc>(param1: options),
        child: _LogPage(visible: open, onMore: widget.onMore),
      ),
    );
  }
}

class _LogPage extends StatefulWidget {
  const _LogPage({required this.visible, required this.onMore});
  final bool visible;
  final void Function(RecordKind kind, String day) onMore;

  @override
  State<_LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<_LogPage> {
  /// A small sheet was put away in this same instant. The phone's Back button reaches the small sheet and the
  /// page under it together: the page must not go back a step as well.
  bool _smallJustClosed = false;

  @override
  void didUpdateWidget(_LogPage old) {
    super.didUpdateWidget(old);
    // Stop listening when the pages go away.
    if (old.visible && !widget.visible) {
      context.read<LogBloc>().cancelDictation();
    }
  }

  /// True when it saved (the pages are closing).
  Future<bool> _save() async {
    final r = await context.read<LogBloc>().save(
      failedMessage: 'log.failed'.tr(),
    );
    if (r == null) return false;
    Haptics.success();
    // One wording whatever was saved (a number, bleeding, a note, or all three), and the day whenever it is
    // not today.
    final today = r.date == todayKey();
    final String message;
    if (r.pending) {
      message = 'log.saved_pending'.tr();
    } else if (!r.entry && r.bleeding == DayBleed.none) {
      // All she did was take the bleeding off the day.
      message = today
          ? 'log.removed'.tr()
          : 'log.removed_day'.tr(namedArgs: {'day': formatDay(r.date)});
    } else {
      final saved = today
          ? 'log.saved'.tr()
          : 'log.saved_day'.tr(namedArgs: {'day': formatDay(r.date)});
      message = r.hard ? '$saved ${'log.saved_hard'.tr()}' : saved;
    }
    showToast(
      message,
      mood: r.pending ? null : (r.hard ? WrenMood.comfort : WrenMood.proud),
    );
    return true;
  }

  /// "Something else": what she has entered is saved first, so nothing is lost and nothing is asked.
  Future<void> _more(RecordKind kind) async {
    final bloc = context.read<LogBloc>();
    final day = bloc.date;
    if (bloc.dirty) {
      if (!await _save()) return;
    } else {
      bloc.close();
    }
    if (!mounted) return;
    widget.onMore(kind, day);
  }

  /// The pinned button: the next page, or Save on the last one (and on the first, when all she is doing is
  /// taking saved bleeding off the day).
  void _primary() {
    final bloc = context.read<LogBloc>();
    if (bloc.isLastStep ||
        (bloc.step == LogStep.pick && bloc.onlyRemovesBleeding)) {
      _save();
    } else {
      bloc.next();
    }
  }

  void _markSmallClosed() {
    _smallJustClosed = true;
    scheduleMicrotask(() => _smallJustClosed = false);
  }

  void _closeSmall() {
    _markSmallClosed();
    context.read<LogBloc>().closeSmallSheets();
  }

  void _keepEditing() {
    _markSmallClosed();
    context.read<LogBloc>().keepEditing();
  }

  /// The phone's Back button: a small sheet first, then the page before, then close (which asks first when
  /// something has been entered).
  void _systemBack() {
    if (_smallJustClosed) return;
    final bloc = context.read<LogBloc>();
    if (bloc.confirmClose) {
      _keepEditing();
      return;
    }
    if (bloc.smallSheetOpen) {
      _closeSmall();
      return;
    }
    if (bloc.back()) return;
    bloc.requestClose();
  }

  @override
  Widget build(BuildContext context) {
    return ZSheet(
      visible: widget.visible,
      onClose: _systemBack,
      full: true,
      // A whole page that comes up over the screen, and draws all of itself (its own title row and button).
      page: true,
      bare: true,
      child: Column(
        children: [
          Expanded(
            child: _Frame(onPrimary: _primary, onMore: _more),
          ),
          // The small sheets. Each takes no room here: it comes up over the page.
          _DaySheet(onClose: _closeSmall),
          _HowLongSheet(onClose: _closeSmall),
          _WhereSheet(onClose: _closeSmall),
          _StoppedSheet(onClose: _closeSmall),
          _DiscardSheet(onKeep: _keepEditing),
        ],
      ),
    );
  }
}

// ---- the frame every page shares -----------------------------------------------------------------

/// Where a page is: the room over its title (the status bar), and its "2 of 4". Given to the page when it is
/// built, so a page that is sliding away keeps its own count.
class _Place {
  const _Place({required this.top, required this.number, required this.count});
  final double top;
  final int number;
  final int count;
}

class _Frame extends StatelessWidget {
  const _Frame({required this.onPrimary, required this.onMore});
  final VoidCallback onPrimary;
  final void Function(RecordKind kind) onMore;

  @override
  Widget build(BuildContext context) {
    final step = context.select((LogBloc b) => b.step);
    final forward = context.select((LogBloc b) => b.forward);
    final number = context.select((LogBloc b) => b.stepNumber);
    final count = context.select((LogBloc b) => b.steps.length);
    final insets = MediaQuery.paddingOf(context);
    // Juno's title row starts 26 under the top edge of its window; on a phone that is under the status bar.
    final place = _Place(
      top: (insets.top > 16 ? insets.top : 16.0) + 10,
      number: number,
      count: count,
    );
    final reduce = MediaQuery.disableAnimationsOf(context);

    final Widget page = switch (step) {
      LogStep.pick => _PickPage(place: place, onMore: onMore),
      LogStep.rate => _RatePage(place: place),
      LogStep.when => _WhenPage(place: place),
      LogStep.more => _MorePage(place: place),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            children: [
              // The pages follow each other sideways: the next one comes in from the right over the one
              // before, which moves a little to the left and fades. Back is the same, the other way.
              Positioned.fill(
                child: ClipRect(
                  child: AnimatedSwitcher(
                    duration: reduce ? Duration.zero : ZMotion.base,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    layoutBuilder: (current, previous) => Stack(
                      fit: StackFit.expand,
                      children: forward
                          ? [...previous, ?current]
                          : [?current, ...previous],
                    ),
                    transitionBuilder: (child, animation) {
                      final coming = child.key == ValueKey(step);
                      // The page that slides the whole width is the one on top: the new page going
                      // forward, the old page going back.
                      final slidesFully = coming == forward;
                      final moved = SlideTransition(
                        position: Tween(
                          begin: Offset(slidesFully ? 1 : -0.25, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: IgnorePointer(ignoring: !coming, child: child),
                      );
                      return slidesFully
                          ? moved
                          : FadeTransition(opacity: animation, child: moved);
                    },
                    child: KeyedSubtree(key: ValueKey(step), child: page),
                  ),
                ),
              ),
              // The list fades out over the pinned button, as Juno's does.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 24,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          ZColors.canvas.withValues(alpha: 0),
                          ZColors.canvas,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        _BottomBar(onPrimary: onPrimary),
      ],
    );
  }
}

/// One page: the round buttons, its title and "2 of 4", then what it asks, which scrolls.
class _StepPage extends StatelessWidget {
  const _StepPage({
    required this.place,
    required this.title,
    required this.children,
  });
  final _Place place;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final hasBack = place.number > 1;
    return ColoredBox(
      color: ZColors.canvas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            // With no back button the title starts 22 from the edge.
            padding: EdgeInsets.fromLTRB(
              hasBack ? _buttonSide : 22,
              place.top,
              _buttonSide,
              0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasBack) ...[
                  RoundIconButton(
                    key: const ValueKey('log-back'),
                    icon: 'chevron-left',
                    label: 'kit.back'.tr(),
                    onPressed: bloc.back,
                  ),
                  const SizedBox(width: 13),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 44,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          // A long title on a narrow phone is drawn smaller: it never runs under the
                          // close button.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Txt(
                              title,
                              header: true,
                              maxLines: 1,
                              maxScale: 1.3,
                              style: ZFont.bold.copyWith(
                                fontSize: 26,
                                height: 32 / 26,
                                letterSpacing: -0.4,
                                color: ZColors.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Txt(
                        'log.step_of'.tr(
                          namedArgs: {
                            'n': '${place.number}',
                            'count': '${place.count}',
                          },
                        ),
                        key: const ValueKey('log-step'),
                        maxScale: 1.4,
                        style: ZFont.regular.copyWith(
                          fontSize: 16,
                          height: 20 / 16,
                          color: ZColors.ink2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ZSpace.xs),
                RoundIconButton(
                  key: const ValueKey('log-close'),
                  icon: 'x',
                  label: 'capture.close'.tr(),
                  onPressed: bloc.requestClose,
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(_side, 22, _side, 28),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The pinned button, and a failed save's message over it.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onPrimary});
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final step = context.select((LogBloc b) => b.step);
    final can = context.select((LogBloc b) => b.canContinue);
    final saving = context.select((LogBloc b) => b.saving);
    final saveError = context.select((LogBloc b) => b.saveError);
    final onlyRemoves = context.select((LogBloc b) => b.onlyRemovesBleeding);
    final removes = context.select((LogBloc b) => b.removesBleeding);
    final what = context.select((LogBloc b) => _newWords(b));
    final onRecord = context.select((LogBloc b) => b.bleedingAsSaved);
    final needsNumber = context.select(
      (LogBloc b) => b.pickPain && b.pain == null,
    );
    final dirty = context.select((LogBloc b) => b.dirty);
    final noteOnly = context.select(
      (LogBloc b) => b.pickNote && !b.pickPain && !b.pickBleed,
    );
    final insets = MediaQuery.paddingOf(context);

    // While the button cannot be pressed, its words say what it is waiting for (Juno: "Pick your symptoms").
    final String label = switch (step) {
      LogStep.pick =>
        onlyRemoves
            ? 'log.save'.tr()
            : what.isNotEmpty
            ? 'log.log_what'.tr(namedArgs: {'what': what})
            // Bleeding already on her record for the day is all that is ticked: she can change how heavy.
            : onRecord
            ? 'log.change_bleeding'.tr()
            : 'log.pick_first'.tr(),
      LogStep.rate =>
        needsNumber ? 'log.choose_number'.tr() : 'log.continue'.tr(),
      LogStep.when => 'log.continue'.tr(),
      LogStep.more =>
        can || saving || dirty
            ? 'log.save'.tr()
            : noteOnly
            ? 'log.write_first'.tr()
            : 'log.nothing_new'.tr(),
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(
        _side,
        ZSpace.xs,
        _side,
        insets.bottom > 13 ? insets.bottom : 13,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // A failed save shows next to the button that failed, never somewhere up the page.
          if (saveError.isNotEmpty) ...[
            InlineError(message: saveError),
            const SizedBox(height: ZSpace.sm),
          ],
          // On the last page, when Save will also take the day's bleeding off: say so beside the button.
          if (step == LogStep.more && removes) ...[
            Txt(
              'log.bleeding_removes'.tr(),
              variant: TxtVariant.caption,
              color: ZColors.ink,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ZSpace.xs),
          ],
          _BigPill(
            key: const ValueKey('log-primary'),
            label: label,
            enabled: can,
            loading: saving,
            onPressed: onPrimary,
          ),
        ],
      ),
    );
  }
}

String _joined(List<String> names) {
  if (names.isEmpty) return '';
  if (names.length == 1) return names.single;
  final and = 'log.name_and'.tr();
  return '${names.sublist(0, names.length - 1).join(', ')} $and ${names.last}';
}

/// What this log adds, as words for the button: "pain", "pain and bleeding", "pain, bleeding and a note".
/// Bleeding that is already on her record for the day, unchanged, is not being logged, so it is not named.
String _newWords(LogBloc b) => _joined([
  if (b.pickPain) 'log.name_pain'.tr(),
  if (b.pickBleed && !b.bleedingAsSaved) 'log.name_bleeding'.tr(),
  if (b.pickNote) 'log.name_note'.tr(),
]);

/// The name of the card on the "when" page: "Pain", "Pain and bleeding", "Note".
String _cardName(LogBloc b) {
  final s = _joined([
    if (b.pickPain) 'log.name_pain'.tr(),
    if (b.pickBleed) 'log.name_bleeding'.tr(),
    if (b.pickNote) 'log.name_note_bare'.tr(),
  ]);
  if (s.isEmpty) return 'log.title'.tr();
  return '${s[0].toUpperCase()}${s.substring(1)}';
}

/// "Thursday 24 September"; a day of another year is written short, with its year.
String _longDay(String key) {
  final p = parseKey(key);
  if (p.y != parseKey(todayKey()).y) return formatDay(key);
  // 0 = Sunday.
  final weekday = DateTime(p.y, p.m0 + 1, p.d, 12).weekday % 7;
  return 'today.long_date'.tr(
    namedArgs: {
      'weekday': 'today.weekday_$weekday'.tr(),
      'day': '${p.d}',
      'month': monthNames[p.m0],
    },
  );
}

// ---- the parts the pages are made of -------------------------------------------------------------

/// Juno's one wide button: a 56 pt pill. Black with white words; grey with white words while it cannot be
/// pressed; [quiet] is the light grey pill with black words ("Keep editing").
class _BigPill extends StatelessWidget {
  const _BigPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.loading = false,
    this.quiet = false,
  });
  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final bool loading;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final fg = quiet ? ZColors.ink : ZColors.onAccent;
    return PressSpring(
      onPressed: onPressed,
      disabled: !enabled || loading,
      to: 0.98,
      semanticsLabel: label,
      builder: (context, pressed, child) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: ZSpace.lg),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: quiet
              ? (pressed ? ZColors.hairline : ZColors.sunken)
              : !enabled
              ? ZColors.borderStrong
              : (pressed ? ZColors.accentPressed : ZColors.accent),
          borderRadius: BorderRadius.circular(ZRadii.pill),
        ),
        child: child,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ...[
            CupertinoActivityIndicator(color: fg),
            const SizedBox(width: ZSpace.xs),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Txt(
                label,
                maxLines: 1,
                maxScale: 1.3,
                style: ZFont.semibold.copyWith(
                  fontSize: 18,
                  height: 24 / 18,
                  color: fg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The white tile with a picture in it, at the start of a card.
class _Tile extends StatelessWidget {
  const _Tile(this.picture, {this.size = 44, this.radius = 10});
  final ClayIconName picture;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: ZColors.surface,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: ClayIcon(picture, size: size * 0.74),
  );
}

/// The small grey label in capitals over a group of cards (Juno's "SYMPTOMS"). A screen reader reads the
/// words as written, not letter by letter.
class _CapsLabel extends StatelessWidget {
  const _CapsLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6, bottom: 12),
    child: Txt(
      text.toUpperCase(),
      semanticsLabel: text,
      header: true,
      maxScale: 1.4,
      style: ZFont.semibold.copyWith(
        fontSize: 15,
        height: 20 / 15,
        letterSpacing: 1.1,
        color: ZColors.ink2,
      ),
    ),
  );
}

/// One card of the first page: a white tile with a picture, the name, and at the end a circle to tick (or an
/// arrow, for a card that opens a form of its own).
class _PickRow extends StatelessWidget {
  const _PickRow({
    super.key,
    required this.picture,
    required this.name,
    required this.onPressed,
    this.ticked,
    this.caption,
    this.captionStrong = false,
  });
  final ClayIconName picture;
  final String name;
  final VoidCallback onPressed;

  /// Null: the card opens a form of its own.
  final bool? ticked;

  /// A quiet line under the name (bleeding already on her record for the day).
  final String? caption;

  /// The caption says what Save will do: it is in ink, and read out when it appears.
  final bool captionStrong;

  @override
  Widget build(BuildContext context) {
    final on = ticked == true;
    final line = caption;
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.xs),
      child: PressSpring(
        onPressed: () {
          KitHaptics.selection();
          onPressed();
        },
        to: 0.985,
        semanticsLabel: line == null ? name : '$name. $line',
        checked: ticked,
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          // With the 2 pt ring, the tile sits 10 from the card's edge.
          padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
          decoration: BoxDecoration(
            color: ZColors.sunken,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: on ? ZColors.ink : const Color(0x00000000),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              _Tile(picture, size: 56, radius: 13),
              const SizedBox(width: ZSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Txt(
                      name,
                      maxScale: 1.4,
                      style: ZFont.semibold.copyWith(
                        fontSize: 18,
                        height: 24 / 18,
                        color: ZColors.ink,
                      ),
                    ),
                    if (line != null)
                      Semantics(
                        liveRegion: captionStrong,
                        child: Txt(
                          line,
                          maxScale: 1.4,
                          style: ZFont.regular.copyWith(
                            fontSize: 14,
                            height: 19 / 14,
                            color: captionStrong ? ZColors.ink : ZColors.ink2,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: ZSpace.sm),
              if (ticked == null)
                ZIcon('chevron-right', size: 20, color: ZColors.ink3)
              else
                _TickCircle(on: on),
            ],
          ),
        ),
      ),
    );
  }
}

/// The circle at the end of a card: an outline, or filled with a tick.
class _TickCircle extends StatelessWidget {
  const _TickCircle({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? ZColors.ink : null,
      border: on ? null : Border.all(color: ZColors.borderStrong, width: 2),
    ),
    child: on
        ? ZIcon('check', size: 15, color: ZColors.onAccent, strokeWidth: 2.4)
        : null,
  );
}

/// A grey card of the later pages: a white tile and the name, then what the page asks about it.
class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.picture,
    required this.name,
    required this.child,
    this.trailing,
  });
  final ClayIconName picture;
  final String name;
  final Widget child;

  /// At the end of the name's line (her pain number; the round mic button).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final end = trailing;
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpace.sm),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ZColors.sunken,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _Tile(picture),
                const SizedBox(width: ZSpace.sm),
                Expanded(
                  child: Txt(
                    name,
                    header: true,
                    maxScale: 1.4,
                    style: ZFont.medium.copyWith(
                      fontSize: 19,
                      height: 24 / 19,
                      color: ZColors.ink,
                    ),
                  ),
                ),
                if (end != null) ...[const SizedBox(width: ZSpace.xs), end],
              ],
            ),
            const SizedBox(height: 15),
            child,
          ],
        ),
      ),
    );
  }
}

/// The white block of rows inside a card, a hairline between them that starts under the rows' names.
class _Rows extends StatelessWidget {
  const _Rows({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: ZColors.surface,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            Container(
              height: 1,
              margin: const EdgeInsets.only(left: 56),
              color: ZColors.hairline,
            ),
          children[i],
        ],
      ],
    ),
  );
}

/// One row of the white block: a line icon, what it asks, and at the end her answer. An answer still to give
/// reads "Add" with an arrow; with [pill] the answer is a grey pill, black while its chooser is open.
class _AskRow extends StatelessWidget {
  const _AskRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onPressed,
    this.pill = false,
    this.open = false,
  });
  final IconName icon;
  final String label;

  /// Her answer in a few words ('' = none yet).
  final String value;
  final VoidCallback onPressed;
  final bool pill;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final Widget end;
    if (pill) {
      end = Container(
        // 37 high with its one line of words.
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: open ? ZColors.ink : ZColors.hairline,
          borderRadius: BorderRadius.circular(ZRadii.pill),
        ),
        child: Txt(
          value,
          maxLines: 1,
          maxScale: 1.3,
          style: ZFont.medium.copyWith(
            fontSize: 16,
            height: 21 / 16,
            color: open ? ZColors.onAccent : ZColors.ink,
          ),
        ),
      );
    } else {
      end = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Txt(
              value.isEmpty ? 'log.add'.tr() : value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              maxScale: 1.3,
              style: ZFont.regular.copyWith(
                fontSize: 16,
                height: 21 / 16,
                color: value.isEmpty ? ZColors.ink2 : ZColors.ink,
              ),
            ),
          ),
          const SizedBox(width: ZSpace.xxs),
          ZIcon('chevron-right', size: 18, color: ZColors.ink3),
        ],
      );
    }
    return PressSpring(
      onPressed: () {
        KitHaptics.selection();
        onPressed();
      },
      scale: false,
      semanticsLabel: value.isEmpty ? label : '$label: $value',
      builder: (context, pressed, child) => ColoredBox(
        color: pressed ? ZColors.sunken : const Color(0x00000000),
        child: child,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.only(right: 10, top: 6, bottom: 6),
          // Her answer takes at most half the row, on one or two lines; the question keeps the rest.
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Center(
                    child: ZIcon(icon, size: 20, color: ZColors.ink2),
                  ),
                ),
                Expanded(
                  child: Txt(
                    label,
                    maxScale: 1.4,
                    style: ZFont.medium.copyWith(
                      fontSize: 17,
                      height: 22 / 17,
                      color: ZColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: ZSpace.xs),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.5),
                  child: end,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---- page 1: what to log -------------------------------------------------------------------------

class _PickPage extends StatelessWidget {
  const _PickPage({required this.place, required this.onMore});
  final _Place place;
  final void Function(RecordKind kind) onMore;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final date = context.select((LogBloc b) => b.date);
    final pain = context.select((LogBloc b) => b.pickPain);
    final bleed = context.select((LogBloc b) => b.pickBleed);
    final note = context.select((LogBloc b) => b.pickNote);
    final onRecord = context.select((LogBloc b) => b.bleedingAsSaved);
    final removes = context.select((LogBloc b) => b.removesBleeding);
    final oldNote = context.select((LogBloc b) => b.savedBleedingNote);
    // The day is in the title, so she sees at once which day this is ("Log yesterday").
    final String title;
    if (date == todayKey()) {
      title = 'log.title_today'.tr();
    } else if (date == addDays(todayKey(), -1)) {
      title = 'log.title_yesterday'.tr();
    } else {
      title = 'log.title_day'.tr(namedArgs: {'day': formatShortDate(date)});
    }
    return _StepPage(
      place: place,
      title: title,
      children: [
        _CapsLabel(_longDay(date), key: const ValueKey('log-date')),
        _PickRow(
          key: const ValueKey('log-pick-pain'),
          picture: ClayIconName.bolt,
          name: 'log.pain'.tr(),
          ticked: pain,
          onPressed: bloc.togglePain,
        ),
        _PickRow(
          key: const ValueKey('log-pick-bleeding'),
          picture: ClayIconName.drop,
          name: 'log.bleeding'.tr(),
          ticked: bleed,
          // Saved bleeding shows ticked, and says so; unticked, the card says what Save will do.
          caption: removes
              ? (oldNote.isEmpty
                    ? 'log.bleeding_removes'.tr()
                    : 'log.bleeding_removes_note'.tr(
                        namedArgs: {'note': oldNote},
                      ))
              : onRecord
              ? 'log.bleeding_on_record'.tr()
              : null,
          captionStrong: removes,
          onPressed: bloc.toggleBleed,
        ),
        _PickRow(
          key: const ValueKey('log-pick-note'),
          picture: ClayIconName.pencil,
          name: 'log.note'.tr(),
          ticked: note,
          onPressed: bloc.toggleNote,
        ),
        const SizedBox(height: ZSpace.lg),
        // The longer forms. They are records of their own (a medicine, an appointment, a result), not part
        // of a day's entry, so each opens its own page.
        _CapsLabel('log.more'.tr()),
        _PickRow(
          picture: ClayIconName.pill,
          name: 'log.more_medicine'.tr(),
          onPressed: () => onMore(RecordKind.medicine),
        ),
        _PickRow(
          picture: ClayIconName.calendar,
          name: 'log.more_appointment'.tr(),
          onPressed: () => onMore(RecordKind.appointment),
        ),
        _PickRow(
          picture: ClayIconName.doctor,
          name: 'log.more_history'.tr(),
          onPressed: () => onMore(RecordKind.history),
        ),
      ],
    );
  }
}

// ---- page 2: how strong, how heavy ---------------------------------------------------------------

class _RatePage extends StatelessWidget {
  const _RatePage({required this.place});
  final _Place place;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final pickPain = context.select((LogBloc b) => b.pickPain);
    final pickBleed = context.select((LogBloc b) => b.pickBleed);
    final pain = context.select((LogBloc b) => b.pain);
    final heaviness = context.select((LogBloc b) => b.heaviness);
    final onRecord = context.select((LogBloc b) => b.bleedingAsSaved);
    return _StepPage(
      place: place,
      title: (pickPain ? 'log.rate_title' : 'log.rate_title_bleeding').tr(),
      children: [
        if (pickPain)
          _Card(
            key: const ValueKey('log-card-pain'),
            picture: ClayIconName.bolt,
            name: 'log.pain'.tr(),
            child: PainSlider(
              value: pain,
              onChanged: bloc.setPain,
              label: 'log.pain_slider'.tr(),
              showLabel: false,
              readout: true,
              look: PainSliderLook.dots,
              minLabel: 'today.min_label'.tr(),
              maxLabel: 'today.max_label'.tr(),
            ),
          ),
        if (pickBleed)
          _Card(
            key: const ValueKey('log-card-bleeding'),
            picture: ClayIconName.drop,
            name: 'log.bleeding'.tr(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Optional, and it says so: a guess must not go into the record.
                Txt.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'log.flow'.tr()),
                      TextSpan(text: 'kit.optional'.tr()),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  maxScale: 1.4,
                  style: ZFont.medium.copyWith(
                    fontSize: 15,
                    height: 20 / 15,
                    color: ZColors.ink2,
                  ),
                ),
                const SizedBox(height: ZSpace.xxs),
                // Never "started / still going / ended": that is worked out from the days beside this one.
                // A tap on the chosen answer takes it off again (bleeding, heaviness not said).
                SegmentedControl<String?>(
                  semanticsLabel: 'log.flow'.tr(),
                  tall: true,
                  // A step darker than the card it sits on.
                  trackColor: ZColors.hairline,
                  options: [
                    SegmentOption(
                      logBleedSpotting,
                      'log.bleeding_spotting'.tr(),
                    ),
                    for (final f in logFlows) SegmentOption(f, f),
                  ],
                  value: heaviness,
                  onChanged: bloc.setHeaviness,
                  onCleared: () => bloc.setHeaviness(null),
                ),
                if (onRecord) ...[
                  const SizedBox(height: ZSpace.xxs),
                  Txt(
                    'log.bleeding_saved'.tr(),
                    variant: TxtVariant.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

// ---- page 3: which day, how long -----------------------------------------------------------------

class _WhenPage extends StatelessWidget {
  const _WhenPage({required this.place});
  final _Place place;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final date = context.select((LogBloc b) => b.date);
    final choosing = context.select((LogBloc b) => b.choosingDate);
    final asksHowLong = context.select((LogBloc b) => b.asksHowLong);
    final howLong = context.select((LogBloc b) => b.howLong.trim());
    final name = context.select((LogBloc b) => _cardName(b));
    final first = context.select(
      (LogBloc b) => b.pickPain
          ? ClayIconName.bolt
          : b.pickBleed
          ? ClayIconName.drop
          : ClayIconName.pencil,
    );
    return _StepPage(
      place: place,
      title: 'log.when_title'.tr(),
      children: [
        _Card(
          picture: first,
          name: name,
          child: _Rows(
            children: [
              _AskRow(
                key: const ValueKey('log-day'),
                icon: 'calendar',
                label: 'log.day'.tr(),
                value: formatRelativeDay(date),
                pill: true,
                open: choosing,
                onPressed: bloc.toggleChoosingDate,
              ),
              // Her own words for how long it has been going on. Asked about pain or a note: it is saved
              // on that entry.
              if (asksHowLong)
                _AskRow(
                  key: const ValueKey('log-how-long'),
                  icon: 'clock',
                  label: 'timeline.how_long'.tr(),
                  value: howLong,
                  onPressed: bloc.toggleHowLong,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---- page 4: anything to add ---------------------------------------------------------------------

class _MorePage extends StatelessWidget {
  const _MorePage({required this.place});
  final _Place place;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final signpost = context.select((LogBloc b) => b.signpost);
    final asksAboutPain = context.select((LogBloc b) => b.asksAboutPain);
    final pain = context.select((LogBloc b) => b.pain);
    final zones = context.select((LogBloc b) => b.zones);
    final impacts = context.select((LogBloc b) => b.impacts);
    final past = context.select((LogBloc b) => !b.isToday);
    final words = context.select((LogBloc b) => b.words);
    final recording = context.select((LogBloc b) => b.recording);
    final seconds = context.select((LogBloc b) => b.seconds);
    final supported = context.select((LogBloc b) => b.voiceSupported);
    final error = context.select((LogBloc b) => b.dictationError);
    return _StepPage(
      place: place,
      title: 'log.more_title'.tr(),
      children: [
        // Fixed line only: no label, no score, nothing stored; the entry saves as usual.
        if (signpost != null) ...[
          ZCard(
            tone: CardTone.sunken,
            child: Semantics(liveRegion: true, child: Txt(signpost)),
          ),
          const SizedBox(height: ZSpace.sm),
        ],
        // Asked only about a number above 0: the two things a doctor asks next, both optional. 0 is her
        // saying "no pain": there is nowhere it is and nothing it stopped.
        if (asksAboutPain)
          _Card(
            key: const ValueKey('log-card-pain'),
            picture: ClayIconName.bolt,
            name: 'log.pain'.tr(),
            trailing: Txt(
              '$pain/10',
              semanticsLabel: 'kit.out_of_10'.tr(namedArgs: {'n': '$pain'}),
              maxScale: 1.3,
              style: ZFont.roundedBold.copyWith(
                fontSize: 19,
                height: 24 / 19,
                color: ZColors.data,
              ),
            ),
            child: _Rows(
              children: [
                _AskRow(
                  key: const ValueKey('log-where'),
                  icon: 'map-pin',
                  label: 'log.where'.tr(),
                  value: zones.join(', '),
                  onPressed: bloc.toggleWhere,
                ),
                _AskRow(
                  key: const ValueKey('log-stopped'),
                  icon: 'activity',
                  label: 'log.stopped_label'.tr(),
                  value: [for (final v in impacts) impactLabel(v, past)]
                      .join(', '),
                  onPressed: bloc.toggleStopped,
                ),
              ],
            ),
          ),
        _Card(
          key: const ValueKey('log-card-note'),
          picture: ClayIconName.pencil,
          name: 'log.note'.tr(),
          // The mic is a round white button at the card's top right, where the phone can turn speech into
          // words (Juno's round buttons are there).
          trailing: supported
              ? RoundIconButton(
                  icon: 'mic',
                  label:
                      (recording ? 'capture.stop_recording' : 'log.note_speak')
                          .tr(),
                  fill: recording ? ZColors.ink : ZColors.surface,
                  iconColor: recording ? ZColors.onAccent : ZColors.ink,
                  onPressed: bloc.toggleMic,
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              CaptureTextBox(
                value: words,
                onChanged: bloc.setWords,
                multiline: true,
                // A box to write in: 140 high, and it grows to 260.
                minLines: 4,
                minHeight: 140,
                maxHeight: 260,
                look: CaptureBoxLook.card,
                placeholder: 'log.note_placeholder'.tr(),
                placeholderColor: ZColors.ink2,
                semanticsLabel: 'log.note_label'.tr(),
              ),
              if (recording) ...[
                const SizedBox(height: ZSpace.sm),
                Waveform(recording: recording, seconds: seconds),
              ],
              if (error.isNotEmpty) ...[
                const SizedBox(height: ZSpace.sm),
                InlineError(message: error),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---- the small sheets ----------------------------------------------------------------------------

/// Which day. It closes as soon as a day is chosen.
class _DaySheet extends StatelessWidget {
  const _DaySheet({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final open = context.select((LogBloc b) => b.choosingDate);
    final date = context.select((LogBloc b) => b.date);
    return ZSheet(
      visible: open,
      onClose: onClose,
      roundClose: true,
      title: 'log.day_title'.tr(),
      child: DayChooser(
        value: date,
        onChanged: context.read<LogBloc>().chooseDate,
      ),
    );
  }
}

/// How long it has been going on, in her own words.
class _HowLongSheet extends StatelessWidget {
  const _HowLongSheet({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final open = context.select((LogBloc b) => b.howLongOpen);
    final value = context.select((LogBloc b) => b.howLong);
    return ZSheet(
      visible: open,
      onClose: onClose,
      roundClose: true,
      title: 'log.how_long_title'.tr(),
      footer: _BigPill(label: 'kit.done'.tr(), onPressed: onClose),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Txt('log.how_long_hint'.tr(), variant: TxtVariant.secondary),
          const SizedBox(height: ZSpace.sm),
          CaptureTextBox(
            value: value,
            onChanged: context.read<LogBloc>().setHowLong,
            look: CaptureBoxLook.plain,
            placeholder: 'timeline.how_long_placeholder'.tr(),
            placeholderColor: ZColors.ink2,
            semanticsLabel: 'timeline.how_long_a11y'.tr(),
            onSubmitted: onClose,
          ),
        ],
      ),
    );
  }
}

/// Where it is: the body picture.
class _WhereSheet extends StatelessWidget {
  const _WhereSheet({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final open = context.select((LogBloc b) => b.whereOpen);
    final zones = context.select((LogBloc b) => b.zones);
    return ZSheet(
      visible: open,
      onClose: onClose,
      roundClose: true,
      title: 'log.where'.tr(),
      footer: _BigPill(label: 'kit.done'.tr(), onPressed: onClose),
      child: ZoneEditor(
        value: zones,
        onChanged: context.read<LogBloc>().setZones,
      ),
    );
  }
}

/// What it stopped her doing: full-width answers, as many as apply.
class _StoppedSheet extends StatelessWidget {
  const _StoppedSheet({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final open = context.select((LogBloc b) => b.stoppedOpen);
    final impacts = context.select((LogBloc b) => b.impacts);
    final past = context.select((LogBloc b) => !b.isToday);
    return ZSheet(
      visible: open,
      onClose: onClose,
      roundClose: true,
      title: 'log.stopped'.tr(),
      footer: _BigPill(label: 'kit.done'.tr(), onPressed: onClose),
      child: ChipGroup.multi(
        semanticsLabel: 'log.stopped_label'.tr(),
        rows: true,
        options: [
          for (final v in impactOptions)
            ChipOption(v, label: impactLabel(v, past)),
        ],
        ghosts: const [],
        exclusive: const ['Nothing today'],
        values: impacts,
        onChanged: context.read<LogBloc>().setImpacts,
      ),
    );
  }
}

/// Closing with something entered: Juno's small sheet. A tile with a cross, the question, one grey line, and
/// two pills side by side.
class _DiscardSheet extends StatelessWidget {
  const _DiscardSheet({required this.onKeep});
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final open = context.select((LogBloc b) => b.confirmClose);
    final removes = context.select((LogBloc b) => b.removesBleeding);
    return ZSheet(
      visible: open,
      onClose: onKeep,
      roundClose: true,
      closeLabel: 'capture.keep_editing'.tr(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 62,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ZColors.sunken,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ZIcon('x', size: 24, color: ZColors.error, strokeWidth: 2.2),
          ),
          const SizedBox(height: ZSpace.md),
          Txt(
            'log.discard_title'.tr(),
            header: true,
            textAlign: TextAlign.center,
            maxScale: 1.3,
            style: ZFont.bold.copyWith(
              fontSize: 24,
              height: 30 / 24,
              letterSpacing: -0.3,
              color: ZColors.ink,
            ),
          ),
          const SizedBox(height: ZSpace.xs),
          Txt(
            // When Save would take bleeding off the day, say what leaving does to it.
            (removes ? 'log.discard_keeps_bleeding' : 'log.discard_text').tr(),
            textAlign: TextAlign.center,
            maxScale: 1.4,
            style: ZFont.regular.copyWith(
              fontSize: 16,
              height: 22 / 16,
              color: ZColors.ink2,
            ),
          ),
          const SizedBox(height: ZSpace.xl),
          Row(
            children: [
              Expanded(
                child: _BigPill(
                  key: const ValueKey('log-keep'),
                  label: 'capture.keep_editing'.tr(),
                  quiet: true,
                  onPressed: onKeep,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BigPill(
                  key: const ValueKey('log-discard'),
                  label: 'capture.discard'.tr(),
                  onPressed: bloc.close,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
