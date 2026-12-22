// Every name the app stores something under on the phone, in one place: Hive box names, the keys inside those
// boxes, and the secure store's entries. Use these constants; never type one of these strings again elsewhere,
// so a reader and a writer cannot drift apart.
//
// The VALUES are what is already on people's phones. Changing one is the same as deleting what was stored
// under it (she is signed out, her settings reset, her offline copy is gone). Add new names; do not edit old
// ones. test/cache/storage_keys_test.dart pins every value.

/// Hive box names (opened in hive_store.dart).
abstract final class HiveBoxes {
  /// Her account details and records for offline use. Encrypted.
  static const cache = 'zeeba_cache';

  /// Symptom notes waiting to be sent. Encrypted.
  static const outbox = 'zeeba_outbox';

  /// Today chats, kept on this phone only. Encrypted.
  static const chats = 'zeeba_chats';

  /// Small settings. Not encrypted: nothing she has recorded goes here.
  static const prefs = 'zeeba_prefs';

  static const encrypted = [cache, outbox, chats];
}

/// Entries in the secure store (keychain / keystore).
abstract final class SecureKeys {
  /// The key the encrypted boxes are written with.
  static const hiveKey = 'zeeba_hive_key';
  static const accessToken = 'zeeba_access_token';
  static const refreshToken = 'zeeba_refresh_token';
}

/// Keys inside the [HiveBoxes.cache] box.
abstract final class CacheKeys {
  static const session = 'session.v1';

  /// Whose records the cache holds.
  static const recordsOwner = 'records.v1.owner';

  /// Every records entry starts with this (the owner entry included).
  static const recordsPrefix = 'records.';

  /// One kind of record; [kindWire] is RecordKind.wire.
  static String records(String kindWire) => 'records.v1.$kindWire';

  /// Her first conversation (JSON: owner + answers) and her daily answers. Health information: kept in this
  /// encrypted box, on this phone only, and removed with it at sign-out (app: blocs/path_bloc.dart).
  static const path = 'path.v1';
  static const dayChecks = 'dayChecks.v1';
}

/// Keys inside the [HiveBoxes.prefs] box.
abstract final class PrefKeys {
  /// Tells a fresh install from an update (token_store.dart).
  static const installMarker = 'zeeba_install_marker';
  static const appLock = 'zeeba_app_lock';
  static const periodTool = 'zeeba.periodTool';
  static const focus = 'zeeba.focus';

  /// "About you" from onboarding: life stage, gender, age group (JSON). Phone only; cleared when the account
  /// on this phone changes (app: blocs/about_bloc.dart).
  static const about = 'zeeba.about';

  static const milestones = 'zeeba.milestones';
  static const tour = 'zeeba.tour.v1';

  /// The period tracker's own guide has been shown (blocs/period_tracker_bloc.dart).
  static const periodGuide = 'zeeba.periodGuide.v1';

  /// 'light' | 'dark'; absent = follow the phone (app: utils/platform/app_appearance.dart).
  static const appearance = 'zeeba.appearance';

  /// Her medicine and appointment reminders (JSON; domain/reminders.dart). Phone only.
  static const reminders = 'zeeba.reminders.v1';
}
