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
//   - Page 1, what to log: one grey card per thing (76 high, 20 corners, 8 apart): a white tile with a
//     picture (56), its name in semibold 18, a circle at the end. A ticked card has a 2 pt ring and its
//     circle is filled with a tick.
//   - Page 2, how strong: one grey card per ticked thing (26 corners, 16 inside): a white tile (44) and the
//     name, two centred lines, then a pill-shaped track with a dot at each number and a white knob
//     (kit/pain_slider.dart, the `dots` look).
//   - Page 3, when: the card holds a WHITE block of rows 58 high, a line icon and a name at the start; an
//     answer still to give is "Add" and an arrow. Each opens a small sheet from the bottom with a round
//     close button. Juno's day is a grey pill (black while its chooser is open): ours is that pill, on
//     page 1 (see below).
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
//   - The day is chosen on page 1, in a grey pill over the cards ("Thursday 24 September"; a tap opens the
//     days), where Juno asks it on page 3. Everything after the first page is about that day: the Bleeding
//     card says what her record holds for it, and a log of bleeding alone or a note alone has no page 3.
//     (Until 19 Dec the day was a row of page 3: bleeding alone walked a page that held nothing else, and
//     a day changed there came after "how heavy" had been answered about another day's record.) From the
//     second page on the day is beside the count ("2 of 4 · Today"), so a page opened part-way still names
//     its day.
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
//     "Body location" does. It and "What it stopped" are rows of page 3 (Juno's page of rows), asked once
//     the number is above 0; the last page is the note alone, as Juno's last page is. (Until 19 Dec they sat
//     on the last page: a tester met the body picture after everything else about the pain was over.)
//   - A page with nothing to ask is left out, so the count can be "2 of 2": bleeding alone is what to log
//     and how heavy; a note alone is what to log and the note; pain is Juno's four (three when the number
//     is 0, which is her saying "no pain": there is nothing to ask about where). Save is on the last page
//     there is. The page-1 button says "Continue", as Juno's does.
//   - "Something else" never saves. The pages step aside for that record's form exactly as she left them
//     and come back when she leaves the form (blocs/capture_bloc.dart, `suspendCapture`). Until 19 Dec the
//     row saved what was ticked on the way: two testers found a pain number and a bleeding day on the
//     record that nobody had pressed Save on.
//   - Bleeding that is already on her record for the day is not ticked when the pages open: the card says
//     what her record holds, and ticking it is how she changes it. The way to take it off is one row under
//     "How heavy", so a note logged later the same day is asked nothing about bleeding.
//
// Logic: blocs/log_bloc.dart. Nothing about WHAT is saved changed: the same `symptom` and `period_day` records.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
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
import '../path/path_words.dart';
import '../path/track_questions.dart';
import 'log_parts.dart';

/// Juno's page margin.
const _side = 16.0;

/// The round back and close buttons sit a little closer to the edge than the page's content.
const _buttonSide = 12.0;

class LogSheet extends StatefulWidget {
  const LogSheet({super.key, required this.onMore});

  /// She chose one of the longer forms under "Something else". Called once these pages have stepped aside
  /// (nothing saved, nothing thrown away), with the day they were for. [hers] is true when they hold
  /// something she ticked, chose or wrote herself: after the form, the caller brings them back with
  /// [CaptureBloc.resumeCapture], or lets them go with [CaptureBloc.closeCapture].
  final void Function(RecordKind kind, String day, bool hers) onMore;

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
      final capture = context.read<CaptureBloc>();
      // Back from a form opened under "Something else": the same pages, as she left them. Anything else is
      // a new log.
      if (!(capture.resuming && _session > 0)) {
        _session += 1;
        _frozen = capture.options;
      }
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
  final void Function(RecordKind kind, String day, bool hers) onMore;

  @override
  State<_LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<_LogPage> {
  /// A small sheet was put away in this same instant. The phone's Back button reaches the small sheet and the
  /// page under it together: the page must not go back a step as well.
  bool _smallJustClosed = false;

  /// The body picture was asked for.
  bool _pictureAsked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _warmBodyPicture();
  }

  @override
  void didUpdateWidget(_LogPage old) {
    super.didUpdateWidget(old);
    // Stop listening when the pages go away.
    if (old.visible && !widget.visible) {
      context.read<LogBloc>().cancelDictation();
    }
    if (!old.visible && widget.visible) _warmBodyPicture();
  }

  /// Fetch the body picture while she is on the first pages, at the size "Where is it?" draws it, so that
  /// sheet does not open on an empty space. (Seen in the web preview on a slow connection, 18 Dec 2026: the
  /// picture came ten seconds after the sheet. On a phone the picture is in the app and this costs nothing.)
  void _warmBodyPicture() {
    if (_pictureAsked || !widget.visible) return;
    _pictureAsked = true;
    final mq = MediaQuery.of(context);
    final column = mq.size.width < ZLayout.maxContentWidth
        ? mq.size.width
        : ZLayout.maxContentWidth;
    final width = (column - 2 * ZLayout.gutter).clamp(0.0, 420.0);
    if (width <= 0) return;
    precacheImage(
      ResizeImage.resizeIfNeeded(
        (width * mq.devicePixelRatio).round(),
        null,
        const AssetImage(bodyImage),
      ),
      context,
      onError: (_, _) {},
    );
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
          ? (r.phoneOnly ? 'path.saved' : 'log.saved').tr()
          : 'log.saved_day'.tr(namedArgs: {'day': formatDay(r.date)});
      message = r.hard ? '$saved ${'log.saved_hard'.tr()}' : saved;
    }
    showToast(
      message,
      mood: r.pending ? null : (r.hard ? WrenMood.comfort : WrenMood.proud),
    );
    return true;
  }

  /// "Something else": that record's own form opens, and these pages step aside for it exactly as she left
  /// them. Nothing is saved here: the one Save is the only thing that writes her record.
  void _more(RecordKind kind) {
    final bloc = context.read<LogBloc>();
    if (bloc.saving) return;
    final day = bloc.date;
    final hers = bloc.holdsHers;
    bloc.setAside();
    widget.onMore(kind, day, hers);
  }

  /// The pinned button: the next page, or Save on the last one.
  void _primary() {
    final bloc = context.read<LogBloc>();
    if (bloc.isLastStep) {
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
      // Back from a form opened under "Something else": that form's "saved" message stays up over the
      // pages as they return.
      keepToast: context.read<CaptureBloc>().resuming,
      child: Column(
        children: [
          Expanded(
            child: _Frame(onPrimary: _primary, onSave: _save, onMore: _more),
          ),
          // The small sheets. Each takes no room here: it comes up over the page.
          _DaySheet(onClose: _closeSmall),
          _SinceSheet(onClose: _closeSmall),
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

/// Where a page is: the room over its title (the status bar), its "2 of 4" and the day it is for. Given to
/// the page when it is built, so a page that is sliding away keeps its own count.
class _Place {
  const _Place({
    required this.top,
    required this.number,
    required this.count,
    required this.date,
  });
  final double top;
  final int number;

  /// How many pages there are, or 0 while that is not known yet (nothing ticked on the first page).
  final int count;
  final String date;
}

class _Frame extends StatelessWidget {
  const _Frame({
    required this.onPrimary,
    required this.onSave,
    required this.onMore,
  });
  final VoidCallback onPrimary;
  final VoidCallback onSave;
  final void Function(RecordKind kind) onMore;

  @override
  Widget build(BuildContext context) {
    final step = context.select((LogBloc b) => b.step);
    final forward = context.select((LogBloc b) => b.forward);
    final number = context.select((LogBloc b) => b.stepNumber);
    // How many pages there are depends on what she ticks (a page with nothing to ask is left out), so
    // until something is ticked there is no total to give: the count says "Step 1". (It said "1 of 4" and
    // then "1 of 2" once Bleeding was ticked: a tester, 19 Dec 2026.)
    final count = context.select(
      (LogBloc b) => b.anyPicked ? b.steps.length : 0,
    );
    final date = context.select((LogBloc b) => b.date);
    final insets = MediaQuery.paddingOf(context);
    // Juno's title row starts 26 under the top edge of its window; on a phone that is under the status bar.
    final place = _Place(
      top: (insets.top > 16 ? insets.top : 16.0) + 10,
      number: number,
      count: count,
      date: date,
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
        _BottomBar(onPrimary: onPrimary, onSave: onSave),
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
    final countStyle = ZFont.regular.copyWith(
      fontSize: 16,
      height: 20 / 16,
      color: ZColors.ink2,
    );
    return ColoredBox(
      color: ZColors.canvas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            // With no back button the title starts 22 from the edge. The 10 under the count line belong to
            // these pinned rows: what scrolls up is cut off 10 under the count, never against its letters
            // (on a short phone a card's name showed right under "2 of 4 · Today": a tester, 19 Dec 2026).
            padding: EdgeInsets.fromLTRB(
              hasBack ? _buttonSide : 22,
              place.top,
              _buttonSide,
              10,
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
                              style: ZFont.display.copyWith(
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
                      // "2 of 4", and from the second page on the day beside it: the first page has the
                      // day in the pill under its title, and a page opened part-way (the tracker's "Log
                      // this day", a bleeding row) must name its day as well.
                      Row(
                        children: [
                          Txt(
                            place.count == 0
                                ? 'log.step_n'.tr(
                                    namedArgs: {'n': '${place.number}'},
                                  )
                                : 'log.step_of'.tr(
                                    namedArgs: {
                                      'n': '${place.number}',
                                      'count': '${place.count}',
                                    },
                                  ),
                            key: const ValueKey('log-step'),
                            maxScale: 1.4,
                            style: countStyle,
                          ),
                          if (hasBack)
                            Flexible(
                              child: Txt(
                                ' · ${formatRelativeDay(place.date)}',
                                key: const ValueKey('log-step-day'),
                                maxLines: 1,
                                maxScale: 1.4,
                                style: countStyle,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                // 12 between a long title and the close button (with 8 they all but touched at 320 wide).
                const SizedBox(width: ZSpace.sm),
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
            child: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    // 12 here and 10 under the count line: the first card starts 22 under the count, as
                    // measured in Juno.
                    padding: const EdgeInsets.fromLTRB(_side, 12, _side, 28),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
                // What scrolls up fades out under the pinned rows, as the page fades out over the pinned
                // button at its other end.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 12,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            ZColors.canvas,
                            ZColors.canvas.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The pinned button, and a failed save's message over it.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onPrimary, required this.onSave});
  final VoidCallback onPrimary;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final step = context.select((LogBloc b) => b.step);
    final last = context.select((LogBloc b) => b.isLastStep);
    final can = context.select((LogBloc b) => b.canContinue);
    final saving = context.select((LogBloc b) => b.saving);
    final saveError = context.select((LogBloc b) => b.saveError);
    final removes = context.select((LogBloc b) => b.removesBleeding);
    final anyPicked = context.select((LogBloc b) => b.anyPicked);
    final needsNumber = context.select(
      (LogBloc b) => b.pickPain && b.pain == null,
    );
    final dirty = context.select((LogBloc b) => b.dirty);
    final pickPath = context.select((LogBloc b) => b.pickPath);
    final hadPath = context.select((LogBloc b) => b.hadLevels);
    final pickNote = context.select((LogBloc b) => b.pickNote);
    final onlyRemoves = context.select((LogBloc b) => b.onlyRemovesBleeding);
    final saveNow = context.select((LogBloc b) => b.canSaveNow);
    final insets = MediaQuery.paddingOf(context);

    // "Continue" until the last page there is, then "Save" (Juno's two words). While the button cannot be
    // pressed, its words say what it is waiting for (Juno: "Pick your symptoms").
    final String label;
    if (last) {
      label = can || saving || dirty
          // When all this log does is take the day's bleeding off, the button says so itself.
          ? (onlyRemoves ? 'log.take_off' : 'log.save').tr()
          // A note she ticked needs words; anything else here is already on her record as it is.
          : step == LogStep.more && pickNote
          ? 'log.write_first'.tr()
          : pickPath && !hadPath
          ? 'path.log_first'.tr()
          : 'log.nothing_new'.tr();
    } else {
      label = switch (step) {
        LogStep.pick => anyPicked ? 'log.continue'.tr() : 'log.pick_first'.tr(),
        LogStep.rate =>
          needsNumber ? 'log.choose_number'.tr() : 'log.continue'.tr(),
        LogStep.when || LogStep.more => 'log.continue'.tr(),
      };
    }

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
          // On the last page, when Save will also take the day's bleeding off: say so beside the button. (On
          // "How heavy" the card says it itself.)
          if (step == LogStep.more && removes) ...[
            Txt(
              'log.bleeding_removes'.tr(),
              variant: TxtVariant.caption,
              color: ZColors.ink,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ZSpace.xs),
          ],
          Row(
            children: [
              // A number is a complete entry: the pages after it are there for whoever wants them.
              if (saveNow) ...[
                Expanded(
                  child: BigPill(
                    key: const ValueKey('log-save-now'),
                    label: 'log.save_now'.tr(),
                    quiet: true,
                    onPressed: onSave,
                  ),
                ),
                const SizedBox(width: ZSpace.xs),
              ],
              Expanded(
                child: BigPill(
                  key: const ValueKey('log-primary'),
                  label: label,
                  enabled: can,
                  loading: saving,
                  onPressed: onPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What a day's bleeding is, in words: "Spotting", "Light", "Medium", "Heavy", or "Bleeding" when how heavy
/// was not said. [value] is [LogBloc.heaviness] or [LogBloc.savedHeaviness].
String _heavinessWords(String value) => switch (value) {
  logBleedSpotting => 'log.bleeding_spotting'.tr(),
  logBleedBleeding => 'log.bleeding'.tr(),
  _ => value,
};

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

/// The day these pages are for, as a pill to tap: it opens the days, to choose another. Juno's day pill (grey;
/// black with white words while its chooser is open), with a calendar and the day written out. On the first
/// page, over the cards: everything after it is about that day.
class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.day,
    required this.open,
    required this.onPressed,
  });

  /// "Thursday 24 September".
  final String day;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: PressSpring(
        // The key is on the pill itself (tests tap it): the row around it is as wide as the page.
        key: const ValueKey('log-day'),
        onPressed: onPressed,
        scale: false,
        semanticsLabel: '${'log.day'.tr()}: $day',
        semanticsHint: 'records.change_day'.tr(),
        builder: (context, pressed, child) => DecoratedBox(
          decoration: BoxDecoration(
            color: open
                ? ZColors.ink
                : (pressed ? ZColors.hairline : ZColors.sunken),
            borderRadius: BorderRadius.circular(ZRadii.pill),
          ),
          child: child,
        ),
        child: ConstrainedBox(
          // A finger's height.
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZIcon(
                  'calendar',
                  size: 18,
                  color: open ? ZColors.onAccent : ZColors.ink2,
                ),
                const SizedBox(width: ZSpace.xs),
                Flexible(
                  child: Txt(
                    day,
                    maxLines: 1,
                    maxScale: 1.3,
                    style: ZFont.medium.copyWith(
                      fontSize: 16,
                      height: 22 / 16,
                      color: open ? ZColors.onAccent : ZColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                ZIcon(
                  'chevron-down',
                  size: 16,
                  color: open ? ZColors.onAccent : ZColors.ink2,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The small grey label over a group of cards (where Juno has "SYMPTOMS"). Written as a sentence, like every
/// label in this app (Records' "Newest first" is the same size and weight).
class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6, bottom: 10),
    child: Txt(
      text,
      header: true,
      maxScale: 1.4,
      style: ZFont.medium.copyWith(
        fontSize: 15,
        height: 20 / 15,
        color: ZColors.ink2,
      ),
    ),
  );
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
    final choosing = context.select((LogBloc b) => b.choosingDate);
    final pain = context.select((LogBloc b) => b.pickPain);
    final bleed = context.select((LogBloc b) => b.pickBleed);
    final note = context.select((LogBloc b) => b.pickNote);
    final path = context.select((LogBloc b) => b.pickPath);
    final hadPath = context.select((LogBloc b) => b.hadLevels);
    final saved = context.select((LogBloc b) => b.savedHeaviness);
    final asSaved = context.select((LogBloc b) => b.bleedingAsSaved);
    final now = context.select((LogBloc b) => b.heaviness);
    final removes = context.select((LogBloc b) => b.removesBleeding);
    final oldNote = context.select((LogBloc b) => b.savedBleedingNote);
    // What the card says under its name when this day already has bleeding on her record: what it holds and
    // how to change it; once she has changed it, what Save will do.
    final String? bleedCaption;
    if (saved == null) {
      bleedCaption = null;
    } else if (removes) {
      bleedCaption = oldNote.isEmpty
          ? 'log.bleeding_off'.tr()
          : 'log.bleeding_removes_note'.tr(namedArgs: {'note': oldNote});
    } else if (!bleed) {
      bleedCaption = 'log.bleeding_on_record'.tr(
        namedArgs: {'what': _heavinessWords(saved)},
      );
    } else if (asSaved) {
      bleedCaption = 'log.bleeding_saved'.tr(
        namedArgs: {'what': _heavinessWords(saved)},
      );
    } else {
      bleedCaption = 'log.bleeding_changes'.tr(
        namedArgs: {'what': _heavinessWords(now ?? logBleedBleeding)},
      );
    }
    // The title says at once whether this is today ("Log today", "Log yesterday"). The day itself is in
    // the pill under it, once: for an earlier day the title used to give the date too ("Log 22 Sep" over
    // "Tuesday 22 September").
    final String title;
    if (date == todayKey()) {
      title = 'log.title_today'.tr();
    } else if (date == addDays(todayKey(), -1)) {
      title = 'log.title_yesterday'.tr();
    } else {
      title = 'log.title_day'.tr();
    }
    return _StepPage(
      place: place,
      title: title,
      children: [
        // Which day: chosen here, first, because the cards under it are about that day's record.
        _DayPill(
          day: _longDay(date),
          open: choosing,
          onPressed: bloc.toggleChoosingDate,
        ),
        TileRow(
          key: const ValueKey('log-pick-pain'),
          picture: ClayIconName.bolt,
          name: 'log.pain'.tr(),
          ticked: pain,
          onPressed: bloc.togglePain,
        ),
        TileRow(
          key: const ValueKey('log-pick-bleeding'),
          picture: ClayIconName.drop,
          name: 'log.bleeding'.tr(),
          ticked: bleed,
          // Bleeding already on her record is not ticked: the card says what the record holds, and ticking
          // it is how she changes it.
          caption: bleedCaption,
          captionStrong: removes || (bleed && saved != null && !asSaved),
          onPressed: bloc.toggleBleed,
        ),
        // Everything else she tracks each day, as ONE card (22 Dec 2026): a card for each would push the
        // note and the longer forms off the page.
        if (bloc.tracks.isNotEmpty)
          TileRow(
            key: const ValueKey('log-pick-path'),
            picture: ClayIconName.sparkle,
            name: 'path.log_card'.tr(),
            caption: hadPath && !path
                ? 'path.log_saved'.tr()
                : trackNames(bloc.tracks),
            captionLines: 2,
            ticked: path,
            onPressed: bloc.togglePath,
          ),
        TileRow(
          key: const ValueKey('log-pick-note'),
          picture: ClayIconName.pencil,
          name: 'log.note'.tr(),
          ticked: note,
          onPressed: bloc.toggleNote,
        ),
        const SizedBox(height: ZSpace.lg),
        // The longer forms. They are records of their own (a medicine, an appointment, a result), not part
        // of a day's entry, so each opens its own page.
        _Label('log.more'.tr()),
        TileRow(
          picture: ClayIconName.pill,
          name: 'log.more_medicine'.tr(),
          onPressed: () => onMore(RecordKind.medicine),
        ),
        TileRow(
          picture: ClayIconName.calendar,
          name: 'log.more_appointment'.tr(),
          onPressed: () => onMore(RecordKind.appointment),
        ),
        TileRow(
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
    final pickPath = context.select((LogBloc b) => b.pickPath);
    final levels = context.select((LogBloc b) => b.levels);
    final pain = context.select((LogBloc b) => b.pain);
    final heaviness = context.select((LogBloc b) => b.heaviness);
    final saved = context.select((LogBloc b) => b.savedHeaviness);
    final asSaved = context.select((LogBloc b) => b.bleedingAsSaved);
    final removes = context.select((LogBloc b) => b.removesBleeding);
    final oldNote = context.select((LogBloc b) => b.savedBleedingNote);
    final asksSince = context.select((LogBloc b) => b.asksSince);
    final since = context.select((LogBloc b) => b.since);
    final fills = context.select((LogBloc b) => b.sinceDays.length);
    final same = context.select((LogBloc b) => b.asLastPain);
    final last = bloc.lastPain;
    // What the line under "No bleeding this day" says. Nothing while the day's bleeding is as her record
    // holds it: the answer above already shows it.
    final String? bleedLine = saved == null || asSaved
        ? null
        : removes
        ? (oldNote.isEmpty
              ? 'log.bleeding_removes'.tr()
              : 'log.bleeding_removes_note'.tr(namedArgs: {'note': oldNote}))
        : 'log.bleeding_was'.tr(namedArgs: {'what': _heavinessWords(saved)});
    return _StepPage(
      place: place,
      // The title is the question when the page asks one thing ("How strong is it?", "How heavy is it?"),
      // and names both when it asks two: each card then carries its own question. With "No bleeding this
      // day" ticked on a page about bleeding alone, it asks what the button under it will do. (19 Dec 2026,
      // a tester: "How strong is it?" sat over a card about how heavy, and "How heavy is it?" over "No
      // bleeding this day".)
      title:
          (pickPath
                  ? (pickPain || pickBleed
                        ? 'log.rate_title_mix'
                        : 'path.log_title')
                  : pickPain && pickBleed
                  ? 'log.rate_title_both'
                  : pickPain
                  ? 'log.rate_title'
                  : removes
                  ? 'log.rate_title_remove'
                  : 'log.rate_title_bleeding')
              .tr(),
      children: [
        if (pickPain)
          LogCard(
            key: const ValueKey('log-card-pain'),
            picture: ClayIconName.bolt,
            name: 'log.pain'.tr(),
            // The card is grey, so the slider's "Clear" pill is white on it (told by OnGrey; without it the
            // pill was the card's own grey and read as a bare word).
            child: OnGrey(
              child: PainSlider(
                value: pain,
                onChanged: bloc.setPain,
                label: 'log.pain_slider'.tr(),
                showLabel: false,
                readout: true,
                // "Clear" under the slider once a number is chosen, as in a saved entry's "How strong"
                // sheet (a tester, 19 Dec 2026: the only way back was page 1 and unticking Pain).
                clearable: true,
                look: PainSliderLook.dots,
                minLabel: 'today.min_label'.tr(),
                maxLabel: 'today.max_label'.tr(),
              ),
            ),
          ),
        // Verity's "Use last pain log": the number and the places in one tap. A row with a tick, so nothing
        // on the page moves when it is used.
        if (pickPain && last != null)
          Padding(
            padding: const EdgeInsets.only(bottom: ZSpace.xs),
            child: TileRow(
              key: const ValueKey('log-same-as-last'),
              picture: ClayIconName.calendar,
              name: 'log.same_as_last'.tr(),
              caption: ['${last.pain}/10', ...last.zones].join(' · '),
              captionLines: 2,
              ticked: same,
              onPressed: bloc.useLastPain,
            ),
          ),
        if (pickBleed)
          LogCard(
            key: const ValueKey('log-card-bleeding'),
            picture: ClayIconName.drop,
            name: 'log.bleeding'.tr(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // With "No bleeding this day" ticked, how heavy is not a question any more: the answers
                // are pale and cannot be pressed until it is unticked. (They keep their room, so the row
                // she has just ticked does not move.)
                IgnorePointer(
                  ignoring: removes,
                  child: ExcludeSemantics(
                    excluding: removes,
                    child: AnimatedOpacity(
                      opacity: removes ? 0.35 : 1,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : ZMotion.fast,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Optional, and it says so: a guess must not go into the record. With bleeding
                          // alone the page's title is the question ("How heavy is it?"), so the card does
                          // not ask it again.
                          // Not while the bleeding is being taken off: "Choose one, or leave it empty"
                          // over answers that cannot be pressed (a tester, 19 Dec 2026). Its room stays,
                          // so nothing moves.
                          Opacity(
                            opacity: removes ? 0 : 1,
                            child: Txt.rich(
                              TextSpan(
                                children: pickPain
                                    ? [
                                        TextSpan(text: 'log.flow'.tr()),
                                        TextSpan(text: 'kit.optional'.tr()),
                                      ]
                                    : [
                                        TextSpan(
                                          text: 'log.flow_optional'.tr(),
                                        ),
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
                          ),
                          const SizedBox(height: ZSpace.xxs),
                          // Never "started / still going / ended": that is worked out from the days
                          // beside this one. A tap on the chosen answer takes it off again (bleeding,
                          // heaviness not said).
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
                        ],
                      ),
                    ),
                  ),
                ),
                // Flo's and Clue's start day, on the one log page: the days since then are saved with this one.
                if (asksSince) ...[
                  const SizedBox(height: ZSpace.sm),
                  LogRows(
                    children: [
                      LogAskRow(
                        key: const ValueKey('log-since'),
                        icon: 'calendar',
                        label: 'log.since'.tr(),
                        value: since == null ? '' : formatDay(since),
                        onPressed: bloc.toggleSince,
                      ),
                    ],
                  ),
                  if (fills > 0) ...[
                    const SizedBox(height: ZSpace.xs),
                    Semantics(
                      liveRegion: true,
                      child: Txt(
                        (fills == 1 ? 'log.since_one' : 'log.since_n').tr(
                          namedArgs: {'n': '$fills'},
                        ),
                        variant: TxtVariant.caption,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
                // A day that already has bleeding on her record: the one way to take it off, and a line that
                // says what her record holds, or what Save will do to it.
                if (saved != null) ...[
                  const SizedBox(height: ZSpace.sm),
                  LogRows(
                    children: [
                      LogTickRow(
                        key: const ValueKey('log-no-bleeding'),
                        label: 'log.no_bleeding'.tr(),
                        on: removes,
                        onPressed: removes
                            ? bloc.restoreBleeding
                            : () => bloc.setBleed(null),
                      ),
                    ],
                  ),
                  if (bleedLine != null) ...[
                    const SizedBox(height: ZSpace.xs),
                    Semantics(
                      liveRegion: removes,
                      child: Txt(
                        bleedLine,
                        variant: TxtVariant.caption,
                        color: removes ? ZColors.ink : null,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        if (pickPath)
          LogCard(
            key: const ValueKey('log-card-path'),
            picture: ClayIconName.sparkle,
            name: 'path.log_card'.tr(),
            child: TrackQuestions(
              tracks: bloc.tracks,
              levels: levels,
              onChanged: bloc.setLevel,
            ),
          ),
      ],
    );
  }
}

// ---- page 3: about the pain: how long, where, what it stopped ------------------------------------

class _WhenPage extends StatelessWidget {
  const _WhenPage({required this.place});
  final _Place place;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final asksHowLong = context.select((LogBloc b) => b.asksHowLong);
    final howLong = context.select((LogBloc b) => b.howLong.trim());
    final asksAboutPain = context.select((LogBloc b) => b.asksAboutPain);
    final pain = context.select((LogBloc b) => b.pickPain ? b.pain : null);
    final zones = context.select((LogBloc b) => b.zones);
    final impacts = context.select((LogBloc b) => b.impacts);
    final past = context.select((LogBloc b) => !b.isToday);
    return _StepPage(
      place: place,
      title: 'log.about_title'.tr(),
      children: [
        // The page is about the pain alone (bleeding and a note have nothing to ask here), so the card is
        // the Pain card, with the number she gave on the page before.
        LogCard(
          key: const ValueKey('log-card-when'),
          picture: ClayIconName.bolt,
          name: 'log.pain'.tr(),
          // The number she gave on the page before, in the data colour.
          trailing: pain == null
              ? null
              : Txt(
                  '$pain/10',
                  semanticsLabel: 'kit.out_of_10'.tr(namedArgs: {'n': '$pain'}),
                  maxScale: 1.3,
                  style: ZFont.roundedBold.copyWith(
                    fontSize: 19,
                    height: 24 / 19,
                    color: ZColors.data,
                  ),
                ),
          child: LogRows(
            children: [
              // Her own words for how long it has been going on. It is saved on the entry.
              if (asksHowLong)
                LogAskRow(
                  key: const ValueKey('log-how-long'),
                  icon: 'clock',
                  label: 'timeline.how_long'.tr(),
                  value: howLong,
                  onPressed: bloc.toggleHowLong,
                ),
              // Asked only about a number above 0: the two things a doctor asks next, both optional. 0 is
              // her saying "no pain": there is nowhere it is and nothing it stopped.
              if (asksAboutPain) ...[
                LogAskRow(
                  key: const ValueKey('log-where'),
                  icon: 'map-pin',
                  label: 'log.where'.tr(),
                  value: zones.join(', '),
                  list: true,
                  onPressed: bloc.toggleWhere,
                ),
                LogAskRow(
                  key: const ValueKey('log-stopped'),
                  icon: 'activity',
                  label: 'log.stopped_label'.tr(),
                  value: [for (final v in impacts) impactLabel(v, past)]
                      .join(', '),
                  list: true,
                  onPressed: bloc.toggleStopped,
                ),
              ],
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
    final words = context.select((LogBloc b) => b.words);
    final recording = context.select((LogBloc b) => b.recording);
    final seconds = context.select((LogBloc b) => b.seconds);
    final supported = context.select((LogBloc b) => b.voiceSupported);
    final error = context.select((LogBloc b) => b.dictationError);
    // After pain or bleeding this is Juno's last page, "Anything else?". A note alone has nothing before it
    // to add to: the page is the note.
    final alone = context.select((LogBloc b) => !b.pickPain && !b.pickBleed);
    return _StepPage(
      place: place,
      title: (alone ? 'log.note_label' : 'log.more_title').tr(),
      children: [
        // Fixed line only: no label, no score, nothing stored; the entry saves as usual.
        if (signpost != null) ...[
          ZCard(
            tone: CardTone.sunken,
            child: Semantics(liveRegion: true, child: Txt(signpost)),
          ),
          const SizedBox(height: ZSpace.sm),
        ],
        LogCard(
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
                // She ticked Note (alone, or with pain or bleeding): she came to write, so the box is ready
                // to type in (not when she came to speak: the keyboard would cover the page). After pain or
                // bleeding without that tick the page only offers a note, and the keyboard stays down.
                autofocus:
                    (alone || bloc.pickNote) && !bloc.options.startRecording,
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

/// The first day of the bleeding. It closes as soon as a day is chosen.
class _SinceSheet extends StatelessWidget {
  const _SinceSheet({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final open = context.select((LogBloc b) => b.sinceOpen);
    final date = context.select((LogBloc b) => b.date);
    final since = context.select((LogBloc b) => b.since);
    return ZSheet(
      visible: open,
      onClose: onClose,
      roundClose: true,
      title: 'log.since'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Txt('log.since_hint'.tr(), variant: TxtVariant.secondary),
          const SizedBox(height: ZSpace.sm),
          DayChooser(
            value: since ?? '',
            month: date,
            min: addDays(date, -LogBloc.sinceReach),
            max: date,
            onChanged: context.read<LogBloc>().setSince,
          ),
        ],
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
      footer: BigPill(label: 'kit.done'.tr(), onPressed: onClose),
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
            autofocus: true,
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
      footer: BigPill(label: 'kit.done'.tr(), onPressed: onClose),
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
      footer: BigPill(label: 'kit.done'.tr(), onPressed: onClose),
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

/// Closing with something entered: Juno's small sheet (kit/ask_sheet.dart).
class _DiscardSheet extends StatelessWidget {
  const _DiscardSheet({required this.onKeep});
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LogBloc>();
    final open = context.select((LogBloc b) => b.confirmClose);
    final removes = context.select((LogBloc b) => b.removesBleeding);
    return AskSheet(
      visible: open,
      title: 'log.discard_title'.tr(),
      // When Save would take bleeding off the day, say what leaving does to it.
      message: (removes ? 'log.discard_keeps_bleeding' : 'log.discard_text')
          .tr(),
      keepLabel: 'capture.keep_editing'.tr(),
      onKeep: onKeep,
      keepKey: const ValueKey('log-keep'),
      actLabel: 'capture.discard'.tr(),
      onAct: bloc.close,
      actKey: const ValueKey('log-discard'),
    );
  }
}
