import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/period_tracker_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(disposeTestStorage);

  test(
    'the period tracker guide is wanted once, and never in the preview',
    () async {
      final dm = await setUpTestApp();
      final b = locator<PeriodTrackerBloc>();
      expect(b.guideWanted, isTrue);
      b.guideShown();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(dm.pref(PrefKeys.periodGuide), isNotNull);
      expect(b.guideWanted, isFalse);
      b.dispose();

      final next = locator<PeriodTrackerBloc>();
      expect(next.guideWanted, isFalse);
      SharedEnv.init(apiUrl: 'http://test', isPreview: true);
      expect(next.guideWanted, isFalse);
      next.dispose();
      SharedEnv.init(apiUrl: 'http://test');
    },
  );
}
