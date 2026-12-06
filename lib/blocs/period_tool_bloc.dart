// App-wide (singleton in the locator). Port of rn_legacy/lib/periodTool.ts.
// The period tracker is a tool she can have on or off. Many women don't have periods (menopause, a
// hysterectomy, never had them, other reasons): the app never asks why, and nothing here is sent anywhere.
// The choice is kept on this phone only.
//   'on' / 'off'  she chose (onboarding, or the switch on the tracker)
//   null          never asked (accounts from before the tool): on only if she has logged period days
// Bleeding itself can always be recorded from Today, whatever this is set to.
import 'package:zeeba_shared/zeeba_shared.dart';

import 'records_bloc.dart';

class PeriodToolBloc extends BaseBloc {
  PeriodToolBloc(super.dataManager, this._records) {
    final v = dataManager.pref(_key);
    if (v == 'on' || v == 'off') choice = v;
    _records.addListener(_onRecords);
  }

  static const _key = PrefKeys.periodTool;
  final RecordsBloc _records;

  /// 'on' | 'off' | null (never asked).
  String? choice;

  /// True when the period tracker should show in the app.
  bool get isOn =>
      choice != null ? choice == 'on' : _records.records.periodDay.isNotEmpty;
  bool _lastOn = false;

  void _onRecords() {
    // Only "never asked" depends on her records; tell listeners when the answer flips.
    if (isOn != _lastOn) {
      _lastOn = isOn;
      notify();
    }
  }

  void set(bool on) {
    choice = on ? 'on' : 'off';
    _lastOn = isOn;
    notify();
    dataManager.setPref(_key, choice);
  }

  /// Sign-out and account deletion: the choice belongs to the account that made it.
  Future<void> clear() async {
    choice = null;
    _lastOn = isOn;
    notify();
    await dataManager.setPref(_key, null);
  }

  @override
  void dispose() {
    _records.removeListener(_onRecords);
    super.dispose();
  }
}
