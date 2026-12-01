// App-wide (singleton in the locator). Port of the store in rn_legacy/components/zeeba/capture/saveMoment.ts
// (shared domain/capture/save_moment.dart has the pure transitions).
//
// The save moment (11 Nov 2026): when an entry is saved it visibly lands on the record. A small chip flies from
// where she saved to the Doctor tab, whose icon bumps as it arrives. This bloc is only the hand-off between the
// place that saved (Today's check-in card, the capture sheet), the flight (SaveFlight) and the tab bar
// ([doctorBump]). Presentation only: nothing here saves or sends anything.
import 'package:flutter/foundation.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeeba_shared/zeeba_shared.dart'
    as domain
    show entryLanded, flightDone;

class SaveMomentBloc extends BaseBloc {
  SaveMomentBloc(super.dataManager);

  SaveMomentState _state = const SaveMomentState();
  int _seq = 0;

  /// The chip in the air, or null.
  Flight? get flight => _state.flight;

  /// Goes up by one each time a chip lands.
  int get bump => _state.bump;

  /// Goes up each time a saved entry lands on the Doctor tab (the tab bar pulses). Mirrors [bump].
  final ValueNotifier<int> doctorBump = ValueNotifier(0);

  /// Call once, right after a successful save. [from]: where the chip starts (global coordinates); null = the
  /// middle of the screen (the capture sheet). [value]: the number she gave, if any.
  void entryLanded({TourRect? from, num? value}) {
    _seq += 1;
    _state = domain.entryLanded(_state, _seq, from: from, value: value);
    notify();
  }

  /// The chip reached the Doctor tab (or there was nowhere to fly to).
  void flightDone(bool bump) {
    _state = domain.flightDone(_state, bump);
    if (!disposed) doctorBump.value = _state.bump;
    notify();
  }

  @override
  void dispose() {
    doctorBump.dispose();
    super.dispose();
  }
}
