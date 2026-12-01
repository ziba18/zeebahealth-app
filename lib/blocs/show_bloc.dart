// Show on screen (port of the state in rn_legacy/app/(tabs)/doctor/show.tsx): the same document as the tab, and
// whether it has scrolled under the Done bar (a hairline appears under the bar then).
import 'package:zeeba_shared/zeeba_shared.dart';

import 'doctor_bloc.dart';

class ShowBloc extends BaseBloc {
  ShowBloc(super.dataManager, this.doctor);

  final DoctorBloc doctor;

  bool scrolled = false;

  void setScrolled(bool next) {
    if (next == scrolled) return;
    scrolled = next;
    notify();
  }
}
