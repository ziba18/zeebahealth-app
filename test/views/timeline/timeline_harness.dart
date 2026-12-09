// Shared setup for the Evidence (timeline) and period tracker tests: the real blocs on preview data (today pinned
// to 24 Sep 2026), a small GoRouter holding the timeline pages, and reduced motion so nothing loops.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/router/go_router.dart';
import 'package:zeebahealth/router/routes.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/views/components/timeline/patterns_view.dart';
import 'package:zeebahealth/views/pages/timeline/bleeding_day_screen.dart';
import 'package:zeebahealth/views/pages/timeline/entry_screen.dart';
import 'package:zeebahealth/views/pages/timeline/period_screen.dart';
import 'package:zeebahealth/views/pages/timeline/period_tracker_screen.dart';
import 'package:zeebahealth/views/pages/timeline/timeline_screen.dart';

import '../../support/app_harness.dart';

/// Preview mode (today = 2026-09-24), the blocs registered, and [records] (default: Sam's seed) loaded.
Future<RecordsBloc> setUpTimeline(
  WidgetTester tester, {
  Buckets? records,
}) async {
  await tester.runAsync(() => setUpTestApp(preview: true));
  resetPatternsMotion();
  final rb = locator<RecordsBloc>();
  await tester.runAsync(() => rb.load('u1'));
  if (records != null) {
    rb.records = records;
    rb.notify();
  }
  return rb;
}

GoRouter timelineRouter(String initial) => AppRouter(
  initialLocation: initial,
  routes: [
    GoRoute(
      path: Routes.today,
      name: RouteNames.today,
      builder: (_, _) => const Center(child: Text('TODAY PAGE')),
    ),
    GoRoute(
      path: Routes.doctor,
      name: RouteNames.doctor,
      builder: (_, _) => const Center(child: Text('DOCTOR PAGE')),
    ),
    GoRoute(
      path: Routes.profile,
      name: RouteNames.profile,
      builder: (_, _) => const Center(child: Text('PROFILE PAGE')),
    ),
    GoRoute(
      path: Routes.timeline,
      name: RouteNames.timeline,
      builder: (_, _) => const TimelineScreen(),
      routes: [
        GoRoute(
          path: 'period-tracker',
          name: RouteNames.periodTracker,
          builder: (_, _) => const PeriodTrackerScreen(),
        ),
        GoRoute(
          path: 'entry/:id',
          name: RouteNames.entry,
          builder: (_, s) => EntryScreen(id: s.pathParameters['id']!),
        ),
        GoRoute(
          path: 'bleeding/:date',
          name: RouteNames.bleedingDay,
          builder: (_, s) => BleedingDayScreen(date: s.pathParameters['date']!),
        ),
        GoRoute(
          path: 'period/:start',
          name: RouteNames.period,
          builder: (_, s) => PeriodScreen(start: s.pathParameters['start']!),
        ),
        GoRoute(
          path: 'record/:kind/:id',
          name: RouteNames.timelineRecord,
          builder: (_, s) => Center(
            child: Text(
              'RECORD ${s.pathParameters['kind']} ${s.pathParameters['id']}',
            ),
          ),
        ),
      ],
    ),
  ],
);

/// Pumps the router at [initial] inside the app's providers, at [width] (phone height), with reduced motion.
Future<GoRouter> pumpTimeline(
  WidgetTester tester,
  String initial, {
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final router = timelineRouter(initial);
  addTearDown(router.dispose);
  await pumpInApp(
    tester,
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: Router.withConfig(config: router),
      ),
    ),
  );
  return router;
}

/// A symptom note record.
Rec<SymptomData> note(
  String id,
  String date,
  String words, {
  num? worst,
  List<String>? zones,
  bool pending = false,
}) => Rec<SymptomData>(
  id: id,
  data: SymptomData(
    date: date,
    words: words,
    worst: worst,
    score: worst,
    zones: zones,
  ),
  createdAt: '${date}T09:00:00.000Z',
  pending: pending,
);

/// A period day record.
Rec<PeriodDayData> periodDay(
  String id,
  String date, {
  String status = 'ongoing',
  String? flow,
}) => Rec<PeriodDayData>(
  id: id,
  data: PeriodDayData(
    date: date,
    status: status,
    isStart: status == 'started',
    flow: flow,
    note: '',
  ),
  createdAt: '${date}T09:00:00.000Z',
);
