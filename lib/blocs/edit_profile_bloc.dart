// Page bloc for Profile → My details (port of the state in rn_legacy/app/(tabs)/profile/edit-profile.tsx).
// Errors are returned as keys into assets/locale/en-uk.json (`profile`); the view translates them.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'user_bloc.dart';

/// Day / month / year boxes → 'YYYY-MM-DD', '' when all empty, null when invalid.
String? birthDateKey(String day, String month, String year) {
  if (day.isEmpty && month.isEmpty && year.isEmpty) return '';
  final d = int.tryParse(day), m = int.tryParse(month), y = int.tryParse(year);
  final thisYear = parseKey(todayKey()).y;
  if (y == null || y < 1900 || y > thisYear) return null;
  if (m == null || m < 1 || m > 12) return null;
  if (d == null || d < 1 || d > daysInMonth(y, m - 1)) return null;
  final key = toKey(y, m - 1, d);
  return key.compareTo(todayKey()) > 0 ? null : key;
}

/// A whole number in [min, max], else null. (RN `Number('')` is 0, which is out of every range used here.)
int? numberInRange(String text, int min, int max) {
  final n = int.tryParse(text);
  return n != null && n >= min && n <= max ? n : null;
}

class EditProfileBloc extends BaseBloc {
  EditProfileBloc(super.dataManager, this._user) {
    final p = _user.profile;
    final dob = p?.dateOfBirth;
    final parts = dob != null && dob.isNotEmpty ? parseKey(dob) : null;
    name = p?.displayName ?? '';
    day = parts != null ? '${parts.d}' : '';
    month = parts != null ? '${parts.m0 + 1}' : '';
    year = parts != null ? '${parts.y}' : '';
    cycle = '${p?.averageCycleLength ?? 28}';
    period = '${p?.averagePeriodLength ?? 5}';
    _saved = _now;
  }

  final UserBloc _user;

  late String name, day, month, year, cycle, period;

  /// Key in profile.json, '' when none.
  String error = '';
  bool saving = false;

  /// What the boxes held when the page opened, or when they were last saved.
  late String _saved;
  String get _now => [name.trim(), day, month, year, cycle, period].join('\n');

  /// Something in the boxes differs from what is saved. The Save pill is grey without it ("No changes to
  /// save"), and leaving with it asks first, as a form does (19 Dec 2026, a tester: Back threw away what
  /// had been typed without a word, and Save could be pressed with nothing changed).
  bool get dirty => _now != _saved;

  /// "Leave without saving?" is up.
  bool asking = false;

  /// She chose to leave without saving: Back goes through.
  bool leaving = false;

  /// Back was pressed. True when the page can go; false when it asked first.
  bool requestBack() {
    if (!dirty || leaving) return true;
    asking = true;
    notify();
    return false;
  }

  void keepEditing() {
    asking = false;
    notify();
  }

  void discard() {
    asking = false;
    leaving = true;
    notify();
  }

  void _touch(void Function() change) {
    change();
    error = '';
    notify();
  }

  void setName(String v) => _touch(() => name = v);
  void setDay(String v) => _touch(() => day = v);
  void setMonth(String v) => _touch(() => month = v);
  void setYear(String v) => _touch(() => year = v);
  void setCycle(String v) => _touch(() => cycle = v);
  void setPeriod(String v) => _touch(() => period = v);

  /// Validates, then PATCH /me and puts the saved profile in UserBloc. True when saved.
  Future<bool> save() async {
    final birth = birthDateKey(day, month, year);
    final cycleDays = numberInRange(cycle, 14, 60);
    final periodDays = numberInRange(period, 1, 15);
    String? err;
    if (name.trim().isEmpty) {
      err = 'profile.err_name';
    } else if (birth == null) {
      err = 'profile.err_dob';
    } else if (cycleDays == null) {
      err = 'profile.err_cycle';
    } else if (periodDays == null) {
      err = 'profile.err_period';
    }
    if (err != null) {
      error = err;
      notify();
      return false;
    }

    saving = true;
    error = '';
    notify();
    try {
      final saved = await run(
        dataManager.updateProfile({
          'display_name': name.trim(),
          'date_of_birth': (birth == null || birth.isEmpty) ? null : birth,
          'average_cycle_length': cycleDays,
          'average_period_length': periodDays,
        }),
      );
      if (saved == null) return false; // page closed
      _user.setProfile(saved);
      _saved = _now;
      return true;
    } catch (_) {
      error = 'profile.err_save';
      return false;
    } finally {
      saving = false;
      notify();
    }
  }
}
