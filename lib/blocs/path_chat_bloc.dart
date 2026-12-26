// Page bloc for the first conversation (views/pages/onboarding/chat_screen.dart). Which question comes next and how a
// typed answer is read are in shared domain/path/path_questions.dart; this holds the answers so far and, at the end,
// saves them once.
//   first time: name (when we have none), her answers, the first day of her last period, the reminder, and the
//     server is told onboarding is done;
//   [edit] (from "Your path"): the questions about her alone; nothing goes to the server.
import 'dart:async';

import 'package:zeeba_shared/zeeba_shared.dart';

import '../utils/platform/analytics.dart';
import '../utils/platform/notifications.dart' as notifications;
import 'path_bloc.dart';
import 'period_tool_bloc.dart';
import 'records_bloc.dart';
import 'user_bloc.dart';

class PathChatBloc extends BaseBloc {
  PathChatBloc(
    super.dataManager,
    this._user,
    this._records,
    this._periodTool,
    this._path, {
    this.edit = false,
    String? from,
    Future<void> Function(bool enabled, String time)? sync,
  }) : _sync = sync ?? notifications.syncDailyLogReminder {
    askName =
        !edit &&
        (SharedEnv.isPreview || !isHumanName(_user.profile?.displayName));
    // One answer to change: the ones before it stay as she gave them.
    if (edit && from != null) {
      final had = _path.answers;
      if (had.keys.any((q) => q.name == from)) {
        for (final q in pathRoute(had)) {
          final a = had[q];
          if (q.name == from || a == null) break;
          _answers[q] = a;
        }
      }
    }
  }

  final UserBloc _user;
  final RecordsBloc _records;
  final PeriodToolBloc _periodTool;
  final PathBloc _path;
  final Future<void> Function(bool, String) _sync;
  final bool edit;
  late final bool askName;

  /// How long the "…" shows before a question (tests set it to zero).
  static Duration pace = const Duration(milliseconds: 650);

  final PathAnswers _answers = {};
  PathAnswers get answers => _answers;

  List<PathQ> get route =>
      pathRoute(_answers, askName: askName, askSetUp: !edit);

  /// The questions she has answered, in order.
  List<PathQ> get answered =>
      route.takeWhile((q) => _answers.containsKey(q)).toList();

  /// The one being asked; null when there are none left.
  PathQ? get current {
    for (final q in route) {
      if (!_answers.containsKey(q)) return q;
    }
    return null;
  }

  /// Choices picked in a question that takes several, before they are sent.
  List<String> picked = const [];

  /// The "…" is showing.
  bool thinking = false;

  /// All questions answered: the path is being put together (0, 1, 2 = the lines showing).
  int building = -1;

  /// It is saved: the view goes on to the path.
  bool done = false;

  /// The save did not work; she can try again.
  bool failed = false;

  /// What she typed could not be used (a day or a time that could not be read, or a question to the app, which it
  /// cannot answer): the question is asked again in other words.
  bool notRead = false;

  /// The fixed 999 / 111 line, when something she typed here needs it. Stays for the rest of the conversation.
  String? signpost;

  /// The question she was answering when it appeared: going back to it, or before it, takes the line away.
  PathQ? _signpostAt;

  String? _lastPeriod;
  bool _periodSaved = false;
  Timer? _timer;

  String? get lastPeriod => _lastPeriod;

  String get firstName {
    final typed = _answers[PathQ.name]?.words.trim() ?? '';
    final n = typed.isNotEmpty ? typed : (_user.profile?.displayName ?? '');
    return isHumanName(n) ? n.trim().split(RegExp(r'\s+')).first : '';
  }

  // ---- answering ------------------------------------------------------------------------------

  void choose(String option) {
    final q = current;
    if (q == null || thinking) return;
    if (pathMulti.contains(q) && option != pathNone) {
      picked = picked.contains(option)
          ? [
              for (final p in picked)
                if (p != option) p,
            ]
          : [...picked, option];
      notify();
      return;
    }
    _answer(q, PathAnswer(picks: [option]));
  }

  /// The day she picked in the calendar.
  void chooseDay(String key) {
    if (current != PathQ.lastPeriod) return;
    _lastPeriod = key;
    _answer(
      PathQ.lastPeriod,
      pathLastPeriodDay(diffDays(key, todayKey()) + 1),
    );
  }

  bool canSend(String text) =>
      !thinking &&
      current != null &&
      (text.trim().isNotEmpty || picked.isNotEmpty);

  /// The send button: what she typed, with whatever she has picked.
  void send(String text) {
    final q = current;
    if (q == null || !canSend(text)) return;
    final words = text.trim();
    if (words.isEmpty) {
      _answer(q, PathAnswer(picks: picked));
      return;
    }
    final urgent = urgentSignpost(words);
    if (urgent != null) {
      signpost = urgent;
      _signpostAt = q;
    }
    if (q == PathQ.name) {
      _answer(q, PathAnswer(words: _nameFrom(words)));
      return;
    }
    if (q == PathQ.lastPeriod) {
      final day = readTypedDay(words, todayKey());
      if (day != null) {
        chooseDay(day);
        return;
      }
      final a = readTyped(q, words, _answers);
      if (a.picks.isEmpty) {
        notRead = true;
        notify();
        return;
      }
    }
    final a = readTyped(q, words, _answers);
    // A question to the app is not an answer, and a reminder needs a time that can be set: asked again, once in
    // other words. (Until 26 Dec 2026 "9pm" quietly meant no reminder, and "what is the weather?" became something
    // to track.)
    if (picked.isEmpty &&
        urgent == null &&
        (isQuestionBack(q, words, _answers) ||
            // Not read as either: guessing "no" would take the tracker and the next period away from her.
            ((q == PathQ.reminder ||
                    q == PathQ.periods ||
                    q == PathQ.lastDays) &&
                a.picks.isEmpty))) {
      notRead = true;
      notify();
      return;
    }
    _answer(
      q,
      picked.isEmpty
          ? a
          : PathAnswer(picks: {...picked, ...a.picks}.toList(), words: words),
    );
  }

  /// "I'm Ziba" → "Ziba".
  static String _nameFrom(String s) {
    final n = s
        .replaceFirst(
          RegExp(
            r"^(hi|hello|hey)?[ ,!]*(i[’']?m|i am|my name is|my name[’']s|it[’']?s|call me)\s+",
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'[.!]+$'), '')
        .trim();
    return n.isEmpty ? s : n;
  }

  /// The name question can be left.
  void skipName() {
    if (current == PathQ.name) _answer(PathQ.name, const PathAnswer());
  }

  void _answer(PathQ q, PathAnswer a) {
    _answers[q] = a;
    picked = const [];
    notRead = false;
    failed = false;
    track(AnalyticsEvent.onboardingStepCompleted, {'step': q.name});
    _think(() {
      if (current == null) unawaited(_build());
    });
  }

  void _think(void Function() then) {
    _timer?.cancel();
    if (pace == Duration.zero) {
      notify();
      then();
      return;
    }
    thinking = true;
    notify();
    _timer = Timer(pace, () {
      thinking = false;
      then();
      notify();
    });
  }

  /// Changes an answer: that question is asked again, and those after it too (they may no longer fit).
  void goBackTo(PathQ q) {
    if (building >= 0 && !failed) return;
    final from = route.indexOf(q);
    if (from < 0) return;
    if (_signpostAt != null && from <= route.indexOf(_signpostAt!)) {
      signpost = null;
      _signpostAt = null;
    }
    for (final later in route.skip(from).toList()) {
      _answers.remove(later);
    }
    _answers.remove(q);
    _stop();
  }

  /// One question back. False when this is the first.
  bool back() {
    if (building >= 0 && !failed) return true;
    final a = answered;
    if (a.isEmpty) return false;
    goBackTo(a.last);
    return true;
  }

  void _stop() {
    _timer?.cancel();
    thinking = false;
    building = -1;
    failed = false;
    notRead = false;
    picked = const [];
    notify();
  }

  // ---- the end --------------------------------------------------------------------------------

  static const buildLines = 3;

  void retry() {
    if (failed) unawaited(_build());
  }

  Future<void> _build() async {
    failed = false;
    building = 0;
    notify();
    final saving = _save();
    for (var i = 1; i < buildLines; i++) {
      if (pace > Duration.zero) await run(Future<void>.delayed(pace * 1.4));
      if (disposed) return;
      building = i;
      notify();
    }
    if (pace > Duration.zero) await run(Future<void>.delayed(pace * 1.4));
    final ok = await saving;
    if (disposed) return;
    if (ok) {
      done = true;
    } else {
      failed = true;
      building = -1;
    }
    notify();
  }

  Future<bool> _save() async {
    try {
      final hasPeriods = pathHasPeriods(_answers);
      if (!edit) {
        final day = _lastPeriod;
        if (day != null &&
            hasPeriods &&
            !_periodSaved) {
          final logged = {for (final r in _records.records.periodDay) r.data.date};
          final today = todayKey();
          final days = [
            for (var i = 0; i < pathLastPeriodDays(_answers); i++) addDays(day, i),
          ].where((d) => d.compareTo(today) <= 0 && !logged.contains(d));
          await run(
            _records.savePeriodDays([
              for (final d in days)
                PeriodDayData(
                  date: d,
                  status: d == day ? 'started' : 'ongoing',
                  isStart: d == day,
                ),
            ]),
          );
          _periodSaved = true;
        }
        final at = _answers[PathQ.reminder]?.picks.firstOrNull ?? 'no';
        final on = at != 'no';
        final time = on ? at : '20:00';
        final name = _answers[PathQ.name]?.words.trim() ?? '';
        final saved = await run(
          dataManager.patch('/me', {
            if (name.isNotEmpty) 'display_name': name,
            'notifications_enabled': on,
            'daily_log_reminder_enabled': on,
            'daily_log_reminder_time': time,
            'onboarding_complete': true,
          }),
        );
        // Asks for notification permission when turning the reminder on; not critical if refused.
        try {
          await run(_sync(on, time));
        } catch (_) {}
        if (saved is Map && saved['onboarding_complete'] == true) {
          _user.setProfile(Profile(saved.cast<String, dynamic>()));
        } else {
          await run(_user.fetchProfile());
        }
        track(AnalyticsEvent.onboardingCompleted, {'reminder': on});
      }
      if (disposed) return false;
      _periodTool.set(hasPeriods);
      _path.setAnswers({
        for (final q in route)
          // Not part of the path: her name and the reminder live in her account, the date on her record.
          if (q != PathQ.name &&
              q != PathQ.reminder &&
              q != PathQ.lastPeriod &&
              q != PathQ.lastDays)
            q: ?_answers[q],
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
