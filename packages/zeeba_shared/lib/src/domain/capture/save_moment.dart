// Port of the data part of rn_legacy/components/zeeba/capture/saveMoment.ts.
// The save moment (11 Nov 2026): when an entry is saved it visibly lands on the record. A small chip flies from
// where she saved to the Doctor tab, whose icon bumps as it arrives. This is only the hand-off between the
// place that saved (Today's check-in card, the capture sheet), the flight (SaveFlight) and the tab bar.
// Presentation only: nothing here saves or sends anything.
//
// The RN zustand store becomes a small app-side ChangeNotifier (in-memory, not persisted) holding a
// [SaveMomentState]; `entryLanded` / `flightDone` below are its transitions.
import '../tour.dart' show TourRect;

class Flight {
  final int id;

  /// Where the chip starts (window coordinates). Null: from the middle of the screen (the capture sheet).
  final TourRect? from;

  /// The number she gave, if any: the chip shows it on the pain ramp. Otherwise it shows a small note glyph.
  final num? value;
  const Flight({required this.id, this.from, this.value});
}

class SaveMomentState {
  final Flight? flight;

  /// Goes up by one each time a chip lands: the Doctor tab icon bumps.
  final int bump;
  const SaveMomentState({this.flight, this.bump = 0});
}

/// Call once, right after a successful save. `seq` is the store's running counter (the RN module-level `seq`),
/// already incremented by the caller.
SaveMomentState entryLanded(
  SaveMomentState s,
  int seq, {
  TourRect? from,
  num? value,
}) => SaveMomentState(
  flight: Flight(id: seq, from: from, value: value),
  bump: s.bump,
);

/// The chip reached the Doctor tab (or there was nowhere to fly to).
SaveMomentState flightDone(SaveMomentState s, bool bump) =>
    SaveMomentState(flight: null, bump: bump ? s.bump + 1 : s.bump);
