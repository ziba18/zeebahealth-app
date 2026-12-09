/// Not on web: always false (callers use share_plus).
Future<bool> browserShareText(String text, String title) async => false;

/// Not on web: always false.
bool browserDownloadText(String text, String fileName, String mimeType) =>
    false;
