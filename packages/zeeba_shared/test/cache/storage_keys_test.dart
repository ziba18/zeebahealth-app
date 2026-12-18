// These names are already on people's phones. If this test fails because a value changed, the change would
// lose what was stored under the old name: put the old value back and add a new name instead.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

void main() {
  test('stored names have not changed', () {
    expect(HiveBoxes.cache, 'zeeba_cache');
    expect(HiveBoxes.outbox, 'zeeba_outbox');
    expect(HiveBoxes.chats, 'zeeba_chats');
    expect(HiveBoxes.prefs, 'zeeba_prefs');
    expect(HiveBoxes.encrypted, isNot(contains(HiveBoxes.prefs)));

    expect(SecureKeys.hiveKey, 'zeeba_hive_key');
    expect(SecureKeys.accessToken, 'zeeba_access_token');
    expect(SecureKeys.refreshToken, 'zeeba_refresh_token');

    expect(CacheKeys.session, 'session.v1');
    expect(CacheKeys.recordsOwner, 'records.v1.owner');
    expect(CacheKeys.records('symptom'), 'records.v1.symptom');

    expect(PrefKeys.installMarker, 'zeeba_install_marker');
    expect(PrefKeys.appLock, 'zeeba_app_lock');
    expect(PrefKeys.periodTool, 'zeeba.periodTool');
    expect(PrefKeys.focus, 'zeeba.focus');
    expect(PrefKeys.about, 'zeeba.about');
    expect(PrefKeys.milestones, 'zeeba.milestones');
    expect(PrefKeys.tour, 'zeeba.tour.v1');
    expect(PrefKeys.periodGuide, 'zeeba.periodGuide.v1');
    expect(PrefKeys.appearance, 'zeeba.appearance');
    expect(PrefKeys.reminders, 'zeeba.reminders.v1');
    expect(focusPrefKey, PrefKeys.focus);
    expect(milestonesPrefKey, PrefKeys.milestones);
    expect(tourPrefKey, PrefKeys.tour);
  });

  test(
    'no two names in one place are the same, and records entries share the prefix',
    () {
      for (final names in [
        [HiveBoxes.cache, HiveBoxes.outbox, HiveBoxes.chats, HiveBoxes.prefs],
        [SecureKeys.hiveKey, SecureKeys.accessToken, SecureKeys.refreshToken],
        [
          CacheKeys.session,
          CacheKeys.recordsOwner,
          CacheKeys.records('symptom'),
        ],
        [
          PrefKeys.installMarker,
          PrefKeys.appLock,
          PrefKeys.periodTool,
          PrefKeys.focus,
          PrefKeys.milestones,
          PrefKeys.tour,
          PrefKeys.periodGuide,
        ],
      ]) {
        expect(names.toSet().length, names.length);
      }
      expect(
        CacheKeys.recordsOwner.startsWith(CacheKeys.recordsPrefix),
        isTrue,
      );
      expect(
        CacheKeys.records('symptom').startsWith(CacheKeys.recordsPrefix),
        isTrue,
      );
      expect(CacheKeys.session.startsWith(CacheKeys.recordsPrefix), isFalse);
    },
  );
}
