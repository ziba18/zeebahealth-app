import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/blocs/milestones_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/platform/milestone_card.dart';
import 'package:zeebahealth/views/components/guide/milestone_host.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

/// Reduce Motion: Wren's breathing does not loop, so the test can settle.
class _Host extends StatelessWidget {
  const _Host();

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: const Stack(children: [SizedBox.expand(), MilestoneHost()]),
  );
}

class _FakeSharer extends MilestoneSharer {
  final shared = <MilestoneCardText>[];
  final messages = <String>[];

  @override
  bool get available => true;
  final styles = <MilestoneCardStyle>[];

  @override
  Future<Uint8List?> preview(
    MilestoneCardText text,
    MilestoneCardStyle style, {
    int width = 432,
  }) async => null;
  @override
  Future<void> share(
    MilestoneCardText text, {
    MilestoneCardStyle style = MilestoneCardStyle.neutral,
    required String message,
    Rect? sharePositionOrigin,
  }) async {
    shared.add(text);
    styles.add(style);
    messages.add(message);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  var serverNotes = <Map<String, dynamic>>[];
  ScriptedAdapter server() {
    var seq = 0;
    return ScriptedAdapter((o) {
      if (o.method == 'GET' && o.path == '/records') {
        return Reply(200, {'records': serverNotes, 'next_cursor': null});
      }
      if (o.method == 'POST' && o.path == '/records') {
        final body = o.data as Map;
        final r = {
          'id': 'n${++seq}',
          'kind': body['kind'],
          'data': body['data'],
          'created_at': 'now',
        };
        serverNotes.add(r);
        return Reply(201, r);
      }
      return const Reply(204);
    });
  }

  Future<void> start(WidgetTester tester) async {
    serverNotes = [];
    await tester.runAsync(() => setUpTestApp(adapter: server()));
    await tester.runAsync(() async {
      await locator<RecordsBloc>().load('u1');
      await locator<MilestonesBloc>().idle;
    });
    await pumpInApp(tester, const _Host());
  }

  Future<void> addNote(WidgetTester tester, {num? worst}) =>
      tester.runAsync(() async {
        await locator<RecordsBloc>().create(
          RecordKind.symptom,
          SymptomData(date: todayKey(), words: 'note', worst: worst),
        );
        await locator<MilestonesBloc>().idle;
      });

  testWidgets(
    'the first note is celebrated once, after the save has settled; Carry on closes it for good',
    (tester) async {
      await start(tester);
      expect(find.text('It’s already on your report'), findsNothing);

      await addNote(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      expect(
        find.text('It’s already on your report'),
        findsNothing,
        reason: 'waits for the toast to be read',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('It’s already on your report'), findsOneWidget);
      expect(find.text('See it on my report'), findsOneWidget);
      expect(locator<MilestonesBloc>().showing, isTrue);

      // The card is 280 wide at most, so it is taller: bring its last button into view before tapping.
      await tester.ensureVisible(find.text('Carry on'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Carry on'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await locator<MilestonesBloc>().idle;
      });
      await tester.pumpAndSettle();
      expect(find.text('It’s already on your report'), findsNothing);
      expect(locator<MilestonesBloc>().showing, isFalse);
      expect(locator<MilestonesBloc>().next, isNull);

      await addNote(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('It’s already on your report'), findsNothing);
    },
  );

  testWidgets('waits while the capture sheet or the tour is on screen', (
    tester,
  ) async {
    await start(tester);
    locator<CaptureBloc>().openCapture();
    await addNote(tester);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('It’s already on your report'), findsNothing);

    locator<CaptureBloc>().closeCapture();
    await tester.runAsync(() async {
      locator<TourBloc>().start();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('It’s already on your report'), findsNothing);

    await tester.runAsync(() async {
      locator<TourBloc>().end();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
    expect(find.text('It’s already on your report'), findsOneWidget);
  });

  testWidgets('a day milestone shows the count of days on the record', (
    tester,
  ) async {
    serverNotes = [];
    await tester.runAsync(() => setUpTestApp(adapter: server()));
    serverNotes.addAll([
      for (final d in ['2026-01-01', '2026-01-02'])
        {
          'id': d,
          'kind': 'symptom',
          'data': {'date': d, 'words': 'x'},
          'created_at': 'now',
        },
    ]);
    await tester.runAsync(() async {
      await locator<RecordsBloc>().load('u1');
      await locator<MilestonesBloc>().idle;
    });
    await pumpInApp(tester, const _Host());
    await addNote(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
    expect(find.text('days on your record'), findsOneWidget);
    expect(find.text('Your record now holds 3 dated days.'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    // Three days unlocks the first picture.
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('New picture unlocked'), findsOneWidget);
  });

  testWidgets(
    'at 7 days she can share a picture of the number; the celebration stays open',
    (tester) async {
      // A phone-sized screen: on the 600-point test default the "Saved" toast covers the card's buttons.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      serverNotes = [];
      await tester.runAsync(() => setUpTestApp(adapter: server()));
      final sharer = _FakeSharer();
      await locator.unregister<MilestoneSharer>();
      locator.registerSingleton<MilestoneSharer>(sharer);
      serverNotes.addAll([
        for (var i = 1; i <= 6; i++)
          {
            'id': 'd$i',
            'kind': 'symptom',
            'data': {'date': '2026-01-0$i', 'words': 'x'},
            'created_at': 'now',
          },
      ]);
      await tester.runAsync(() async {
        await locator<RecordsBloc>().load('u1');
        await locator<MilestonesBloc>().idle;
      });
      await pumpInApp(tester, const _Host());
      await addNote(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pumpAndSettle();

      expect(find.text('7'), findsOneWidget);
      expect(
        find.text(
          'The picture shows the number of days and nothing you’ve recorded.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(sharer.shared.single.days, 7);
      expect(
        sharer.styles.single,
        MilestoneCardStyle.neutral,
      ); // the 7-day design
      expect(find.text('New picture unlocked'), findsOneWidget);
      expect(sharer.shared.single.label, 'days on my record');
      expect(sharer.shared.single.brand, 'Zeeba Health');
      expect(sharer.messages.single, '7 days on my record with Zeeba Health.');
      expect(find.text('Carry on'), findsOneWidget);
    },
  );

  testWidgets('a hard day (8 or worse) is never celebrated on the spot', (
    tester,
  ) async {
    await start(tester);
    await addNote(tester, worst: 9);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('It’s already on your report'), findsNothing);
    expect(locator<MilestonesBloc>().saved.held.single.id, MilestoneId.first);
  });
}
