// App-wide (singleton in the locator). Her own reminders for a medicine or a doctor's appointment
// (rules: zeeba_shared domain/reminders.dart). Kept on this phone only: nothing here goes to the server or
// into her report. Each change is saved, then the phone's notifications and the home-screen widget are
// brought in line with it.
import 'package:zeeba_shared/zeeba_shared.dart';

typedef RemindersSync = Future<void> Function(RemindersState state);

class RemindersBloc extends BaseBloc {
  RemindersBloc(
    super.dataManager, {
    this._schedule,
    this._widget,
    this._askPermission,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    state = RemindersState.decode(dataManager.pref(_key));
  }

  static const _key = PrefKeys.reminders;
  final RemindersSync? _schedule;
  final RemindersSync? _widget;
  final Future<bool> Function()? _askPermission;
  final DateTime Function() _clock;

  late RemindersState state;

  /// False after she was asked and the phone said no (the screen then says where to switch it on).
  bool notificationsAllowed = true;

  DateTime get now => _clock();
  List<Reminder> get sorted => sortReminders(state.items, now);
  Reminder? get next => nextReminder(state.items, now);
  bool get isFull => state.items.length >= maxReminders;
  int count(ReminderKind kind) =>
      state.items.where((r) => r.kind == kind).length;

  /// Adds one and returns it (null when the list is full or the time / day cannot be read).
  Future<Reminder?> add({
    required ReminderKind kind,
    required String time,
    String label = '',
    String? date,
    ReminderLead lead = ReminderLead.hourBefore,
  }) async {
    if (isFull || parseClock(time) == null) return null;
    final isAppointment = kind == ReminderKind.appointment;
    if (isAppointment && (date == null || parseDay(date) == null)) return null;
    final r = Reminder(
      id: state.nextId,
      kind: kind,
      label: label.trim(),
      time: time,
      date: isAppointment ? date : null,
      lead: lead,
    );
    // Ask only when there is something to show; "no" still keeps the reminder in the list and on the widget.
    notificationsAllowed = await _askPermission?.call() ?? true;
    await _set(state.copyWith(items: [...state.items, r]));
    return r;
  }

  Future<void> update(Reminder r) => _set(
    state.copyWith(items: [for (final x in state.items) x.id == r.id ? r : x]),
  );

  Future<void> toggle(int id, bool on) => _set(
    state.copyWith(
      items: [for (final x in state.items) x.id == id ? x.copyWith(on: on) : x],
    ),
  );

  Future<void> remove(int id) => _set(
    state.copyWith(
      items: [
        for (final x in state.items)
          if (x.id != id) x,
      ],
    ),
  );

  Future<void> setShowNames(bool on) => _set(state.copyWith(showNames: on));

  /// App start and each return to the app: the widget's list moves on with the clock, and a one-shot
  /// appointment alert that has fired is dropped from the schedule.
  Future<void> refresh() => _sync();

  /// Sign-out and account deletion: the reminders belong to the account that made them.
  Future<void> clear() async {
    state = const RemindersState();
    notify();
    await dataManager.setPref(_key, null);
    await _sync();
  }

  Future<void> _set(RemindersState next) async {
    state = next;
    notify();
    await dataManager.setPref(
      _key,
      next.items.isEmpty && !next.showNames ? null : next.encode(),
    );
    await _sync();
  }

  Future<void> _sync() async {
    try {
      await _schedule?.call(state);
      await _widget?.call(state);
    } catch (_) {
      // Saved either way; the next change or app start tries again.
    }
  }
}
