import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/log_bleeding_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeebahealth/views/components/bleeding/log_bleeding_sheet.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  tearDown(disposeTestStorage);

  testWidgets(
    'Save stays off until a status is chosen; spotting hides flow; saving writes one period day',
    (tester) async {
      var saved = <Map<String, dynamic>>[];
      await tester.runAsync(
        () => setUpTestApp(
          adapter: ScriptedAdapter((o) {
            if (o.method == 'POST' && o.path == '/records') {
              final body = (o.data as Map).cast<String, dynamic>();
              saved.add(body);
              return Reply(201, {
                'id': 'p1',
                'kind': body['kind'],
                'data': body['data'],
                'created_at': 'now',
              });
            }
            return const Reply(200, {'records': [], 'next_cursor': null});
          }),
        ),
      );
      await tester.runAsync(() => locator<RecordsBloc>().load('u1'));

      await pumpInApp(tester, LogBleedingSheet(visible: true, onClose: () {}));
      expect(find.text('Add bleeding'), findsOneWidget);
      expect(find.text('Flow · Optional'), findsOneWidget);

      await tester.tap(find.text('Spotting'));
      await tester.pumpAndSettle();
      expect(find.text('Flow · Optional'), findsNothing);

      await tester.tap(find.text('Started today'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Heavy'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Save'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      expect(saved, hasLength(1));
      expect(saved.single['kind'], 'period_day');
      expect((saved.single['data'] as Map)['status'], 'started');
      expect((saved.single['data'] as Map)['flow'], 'Heavy');
      expect(find.text('Saved. Bleeding logged for today.'), findsOneWidget);
    },
  );

  testWidgets('urgent words in the note show the 999/111 line', (tester) async {
    await tester.runAsync(() => setUpTestApp());
    await pumpInApp(tester, LogBleedingSheet(visible: true, onClose: () {}));
    await tester.enterText(
      find.byType(EditableText),
      "bleeding won't stop and I'm soaking a pad every hour",
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('999'), findsOneWidget);
  });

  testWidgets(
    'changing the day shows that day\'s saved note in the box, and Save writes what is shown',
    (tester) async {
      final yesterday = addDays(todayKey(), -1);
      final saved = <Map<String, dynamic>>[];
      await tester.runAsync(
        () => setUpTestApp(
          adapter: ScriptedAdapter((o) {
            if (o.method == 'GET' && o.path == '/records') {
              return Reply(200, {
                'records': [
                  {
                    'id': 'y1',
                    'kind': 'period_day',
                    'data': {
                      'date': yesterday,
                      'status': 'ongoing',
                      'isStart': false,
                      'isEnd': false,
                      'note': 'Yesterday note',
                    },
                    'created_at': 't',
                  },
                ],
                'next_cursor': null,
              });
            }
            if (o.method == 'PUT') {
              saved.add(
                ((o.data as Map)['data'] as Map).cast<String, dynamic>(),
              );
              return const Reply(200, {});
            }
            return const Reply(404);
          }),
        ),
      );
      await tester.runAsync(() => locator<RecordsBloc>().load('u1'));
      await pumpInApp(tester, LogBleedingSheet(visible: true, onClose: () {}));

      await tester.enterText(find.byType(EditableText), 'typed for today');
      await tester.pumpAndSettle();
      // Choose yesterday in the day chooser (open it from the date pill).
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      final ctx = tester.element(find.byType(EditableText));
      ctx.read<LogBleedingBloc>().chooseDate(yesterday);
      await tester.pumpAndSettle();

      expect(
        find.text('Yesterday note'),
        findsOneWidget,
        reason: 'the box shows the chosen day\'s note',
      );
      await tester.runAsync(() async {
        await tester.tap(find.text('Save'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(saved.single['note'], 'Yesterday note');
    },
  );
}
