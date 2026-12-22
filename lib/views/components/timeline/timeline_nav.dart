// Routes into Timeline's detail screens and the shared "back" behaviour for them.
// Port of the routing part of rn_legacy/components/zeeba/timeline/navigation.ts.
// `from` = the visible title of the screen the detail was opened from (BackChevron label). It travels as a
// `?from=` query parameter on the detail's URL (the paths themselves come from Routes.*), so web links and
// back/forward keep it.
//
// Not ported: revealConfirm / useScrollRef / revealBlock (React Native Web ref workarounds; the Flutter screens
// bring a just-opened block into view with Scrollable.ensureVisible) and stackToRoot (the tab shell already
// resets a tab's stack on every tab press: MainShell `goBranch(initialLocation: true)`).
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../blocs/capture_bloc.dart';
import '../../../router/routes.dart';

Map<String, String> _q(String from) => {'from': from};

void openEntry(BuildContext context, String id, {String from = 'Records'}) =>
    context.pushNamed(
      RouteNames.entry,
      pathParameters: {'id': id},
      queryParameters: _q(from),
    );

/// A saved bleeding day → the log pages for that day: the one place a day's bleeding is changed or taken off
/// (18 Dec 2026). Before, it opened a page of its own, "Bleeding", which asked other questions in other words
/// (started / still going / ended, a flow of "None", a note of its own).
///
/// They open on the page about the bleeding ("How heavy is it?"), with what her record holds for that day
/// there to change and the way to take it off under it: the row she pressed was about bleeding. Back is the
/// first page, "what to log". (19 Dec 2026, a tester: a day pressed in a period's page opened the first page
/// with Bleeding unticked, and it had to be ticked and "Continue" pressed to reach what the row was about.)
void openLogDay(BuildContext context, String date) =>
    context.read<CaptureBloc>().openCapture(
      CaptureOptions(
        date: date,
        mode: CaptureMode.type,
        start: LogStart.bleeding,
      ),
    );

/// The period tracker tool (opened from Today, What you track and the Records calendar).
void openPeriodTracker(BuildContext context, {String from = 'Records'}) =>
    context.pushNamed(RouteNames.periodTracker, queryParameters: _q(from));

/// A run of consecutive bleeding days (List card) → the list of those days.
void openPeriod(
  BuildContext context,
  String start, {
  String from = 'Records',
}) => context.pushNamed(
  RouteNames.period,
  pathParameters: {'start': start},
  queryParameters: _q(from),
);

/// 'appointments' | 'medicines' | 'history'.
void openRecord(
  BuildContext context,
  String kind,
  String id, {
  String from = 'Records',
}) => context.pushNamed(
  RouteNames.timelineRecord,
  pathParameters: {'kind': kind, 'id': id},
  queryParameters: _q(from),
);

/// Tab root for a `from` label, used when there is no history to go back to.
/// Screen title → the NAME of that tab's root route.
const _roots = <String, String>{
  'Today': RouteNames.today,
  'Timeline': RouteNames.timeline,
  'For my doctor': RouteNames.doctor,
  'Evidence': RouteNames.timeline,
  'Records': RouteNames.timeline,
  'Charts': RouteNames.charts,
  'Profile': RouteNames.profile,
};

const _knownLabels = {
  'Today',
  'Evidence',
  'Records',
  'Charts',
  'Timeline',
  'For my doctor',
  'Profile',
  'Your path',
  'What you track',
  'Period',
  'Period tracker',
  'Spotting',
  'Medicines',
  'Treatments tried',
  'Appointments',
  'Health history',
};
// "14 Jul", "14–29 Jul", "14 Jul–29 Sep 2026": the date-range titles of period runs.
final _dateLabel = RegExp(
  r'^\d{1,2}(?: [A-Za-z]{3}(?: \d{4})?)?(?:–\d{1,2} [A-Za-z]{3}(?: \d{4})?)?$',
);

/// A back-button label taken from a link's `from` param. Anything that is not a screen title or a date range
/// falls back, so a crafted zeebahealth:// link cannot put its own text in the app's chrome.
String safeBackLabel(String? raw, {String fallback = 'Records'}) {
  final v = raw?.trim();
  return v != null &&
          v.isNotEmpty &&
          (_knownLabels.contains(v) || _dateLabel.hasMatch(v))
      ? v
      : fallback;
}

/// The `from` label of the current route (`?from=`), checked by [safeBackLabel].
String fromLabelOf(BuildContext context) {
  String? raw;
  try {
    raw = GoRouterState.of(context).uri.queryParameters['from'];
  } catch (_) {
    raw = null; // not under a GoRouter (tests that pump a screen on its own)
  }
  return safeBackLabel(raw);
}

/// Back to the screen named by `from`.
/// - Opened from another tab's root (e.g. Today's latest note): go to that tab. A plain pop could land on the
///   Timeline list instead when the Timeline stack already had the list under this detail.
/// - Otherwise pop when there is history, else the Timeline list.
void goBack(BuildContext context, String from) {
  final root = _roots[from];
  if (root != null &&
      from != 'Timeline' &&
      from != 'Evidence' &&
      from != 'Records') {
    context.pushNamed(root);
  } else if (context.canPop()) {
    context.pop();
  } else {
    context.pushNamed(RouteNames.timeline);
  }
}

/// Pause before navigating / opening another sheet after closing a sheet (its fade must finish first).
const afterSheet = Duration(milliseconds: 460);
