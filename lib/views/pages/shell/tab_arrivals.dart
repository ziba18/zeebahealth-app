// Coming to a tab from another one. The tabs shell (main_shell.dart) says when it happens; a page that should
// start afresh each time she comes to it listens: Records shows its list from the top with no search left in
// the box, Profile is at its top. (A tab's page is kept alive while she is on the others, so without this it
// comes back exactly as she left it: 19 Dec 2026, a tester logged an entry, opened Records to look for it and
// met a calendar on a month she had browsed to earlier.)
//
// Coming BACK to a page is not an arrival: from a page opened on top of it (a saved entry, a form, a period's
// days, the period tracker), or to a tab from Profile, which she opened over that tab. The page is then as
// she left it.
import 'package:flutter/foundation.dart';

/// The tabs' places in the shell, in the order router/app_routes.dart builds them.
const todayTab = 0;
const recordsTab = 1;
const chartsTab = 2;
const doctorTab = 3;
const profileTab = 4;

class TabArrivals extends ChangeNotifier {
  /// The tab she has just come to.
  int tab = todayTab;

  void arrive(int index) {
    tab = index;
    notifyListeners();
  }
}

/// One for the app: the shell calls [TabArrivals.arrive], pages listen.
final tabArrivals = TabArrivals();
