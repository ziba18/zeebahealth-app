// Settings the shared layer needs from the app, set once at bootstrap (SharedEnv.init in main.dart).
// The app reads them from --dart-define (lib/utils/config.dart); the shared package never reads defines itself.

class SharedEnv {
  SharedEnv._();

  static String apiUrl = 'http://localhost:8000';

  /// Design-preview mode: signed in as Sam, records in memory, no network.
  static bool isPreview = false;

  /// "Today" for the seeded Sam persona, so seed dates read naturally ("This week", "Today").
  static String previewToday = '2026-09-24';
  static String previewUserId = 'preview-sam';

  /// Design preview only: Sam's record also holds made-up recent entries (an entry on each of the last 14
  /// days, and the 12 weeks before her first note), so every dashboard has something to draw. Set by the app's
  /// main(); tests leave it off and see the plain seed.
  static bool previewRecent = false;

  static void init({
    required String apiUrl,
    bool isPreview = false,
    String? previewToday,
    String? previewUserId,
    bool previewRecent = false,
  }) {
    SharedEnv.apiUrl = apiUrl;
    SharedEnv.isPreview = isPreview;
    SharedEnv.previewRecent = isPreview && previewRecent;
    if (previewToday != null) SharedEnv.previewToday = previewToday;
    if (previewUserId != null) SharedEnv.previewUserId = previewUserId;
  }
}
