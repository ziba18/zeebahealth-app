// Pumps a widget inside the app's real providers, localization and theme, on a test DataManager.
import 'dart:convert';
import 'dart:io';

// ignore: implementation_imports
import 'package:easy_localization/src/localization.dart';
// ignore: implementation_imports
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/period_tool_bloc.dart';
import 'package:zeebahealth/blocs/reminders_bloc.dart';
import 'package:zeebahealth/blocs/milestones_bloc.dart';
import 'package:zeebahealth/blocs/tour_bloc.dart';
import 'package:zeebahealth/blocs/chat_bloc.dart';
import 'package:zeebahealth/blocs/about_bloc.dart';
import 'package:zeebahealth/blocs/focus_bloc.dart';
import 'package:zeebahealth/blocs/save_moment_bloc.dart';
import 'package:zeebahealth/blocs/subscription_bloc.dart';
import 'package:zeebahealth/blocs/capture_bloc.dart';
import 'package:zeebahealth/styles/app_theme.dart';
import 'package:zeebahealth/utils/locale_loader.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/main_providers.dart';
import 'package:zeebahealth/views/components/kit/kit.dart';

import 'fakes.dart';

/// Registers the app's blocs on a test DataManager (no network unless [adapter] is given).
Future<DataManager> setUpTestApp({
  ScriptedAdapter? adapter,
  bool preview = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  SharedEnv.init(apiUrl: 'http://test', isPreview: preview);
  await locator.reset();
  final dm = await testDataManager(
    secure: {'zeeba_access_token': 't', 'zeeba_refresh_token': 'r'},
  );
  if (adapter != null) dm.api.dio.httpClientAdapter = adapter;
  await GetItLocator.setUpWith(dm);
  // Create the app-wide blocs here, off the widget-test clock: some save to storage when records arrive
  // (milestones), and a storage write that starts on the fake clock never finishes, so tearDown would hang.
  for (final create in <void Function()>[
    () => locator<RecordsBloc>(),
    () => locator<PeriodToolBloc>(),
    () => locator<RemindersBloc>(),
    () => locator<MilestonesBloc>(),
    () => locator<TourBloc>(),
    () => locator<ChatBloc>(),
    () => locator<FocusBloc>(),
    () => locator<AboutBloc>(),
    () => locator<SaveMomentBloc>(),
    () => locator<CaptureBloc>(),
    () => locator<SubscriptionBloc>(),
  ]) {
    create();
  }
  return dm;
}

/// assets/locale/en-uk.json, read from disk once: easy_localization's own loader uses real async
/// asset I/O, which the widget-test clock doesn't wait for.
Map<String, dynamic>? _stringsCache;
Map<String, dynamic> get _strings => _stringsCache ??= jsonDecode(
  File('assets/locale/en-uk.json').readAsStringSync(),
) as Map<String, dynamic>;

/// On a phone or simulator (integration_test with `-d`) there is no project folder to read from: take the
/// strings from the app's own bundle. Call inside `tester.runAsync` before [loadTestStrings]. Does nothing on
/// the computer, where the file is there.
Future<void> preloadTestStrings() async {
  if (_stringsCache != null || File('assets/locale/en-uk.json').existsSync()) {
    return;
  }
  _stringsCache = jsonDecode(
    await rootBundle.loadString('assets/locale/en-uk.json'),
  ) as Map<String, dynamic>;
}

/// Loads the app's strings into easy_localization's instance (what `'key'.tr()` reads).
void loadTestStrings() =>
    Localization.load(appLocale, translations: Translations(_strings));

Future<void> pumpInApp(WidgetTester tester, Widget child) async {
  loadTestStrings();
  await tester.pumpWidget(_app(child));
  await tester.pumpAndSettle();
}

// No EasyLocalization widget: views translate with `'key'.tr()`, which reads the Localization instance loaded
// above. (The widget's own async load is unreliable under the widget-test clock.)
Widget _app(Widget child) => MultiProvider(
  providers: mainProviders,
  child: MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: Stack(children: [child, const ToastHost()])),
  ),
);

/// Sets the 0 to 10 slider on the page to [n] with one tap on its line, as a finger would. For the slider with
/// a dot at each number (PainSliderLook.dots: the log pages and a saved note's "How strong"). Its knob keeps
/// inside the pill-shaped line, which is 44 high, so 0 sits 22 in from the line's left edge and 10 sits 22 in
/// from its right edge. The tap is in the middle of the line's height.
Future<void> tapPainNumber(WidgetTester tester, int n) async {
  final track = find.byKey(const ValueKey('pain-slider-track')).last;
  await tester.ensureVisible(track);
  await tester.pumpAndSettle();
  final r = tester.getRect(track);
  await tester.tapAt(Offset(r.left + 22 + (r.width - 44) * n / 10, r.top + 24));
  await tester.pumpAndSettle();
}
