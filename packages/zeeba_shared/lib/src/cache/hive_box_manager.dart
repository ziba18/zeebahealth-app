// Opens Hive boxes in one place: a box that is already open is reused, and one that was closed while it was
// being reached for is opened again. Boxes stay open for the life of the app (Hive's own advice); nothing
// here closes a box after use. Log lines carry the box name and the error only, never what a box holds.
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

class HiveBoxManager {
  /// The open box called [boxName], opening it if needed. [cipher] is only used when the box has to be opened.
  static Future<Box<T>> getBox<T>(String boxName, {HiveCipher? cipher}) async {
    try {
      if (Hive.isBoxOpen(boxName)) return Hive.box<T>(boxName);
      return await Hive.openBox<T>(boxName, encryptionCipher: cipher);
    } catch (e) {
      // Closed between the check and the use: open it again once.
      if (e.toString().contains('Box has already been closed')) {
        if (kDebugMode) debugPrint('Hive: box was closed, reopening: $boxName');
        return Hive.openBox<T>(boxName, encryptionCipher: cipher);
      }
      if (kDebugMode) debugPrint('Hive: could not open box $boxName: $e');
      rethrow;
    }
  }

  /// Closes [box] if it is open. A failure to close is logged, not thrown.
  static Future<void> closeBox(Box box) async {
    if (!box.isOpen) return;
    try {
      await box.close();
    } catch (e) {
      if (kDebugMode) debugPrint('Hive: could not close box ${box.name}: $e');
    }
  }

  /// Runs [operation] on the box called [boxName]. The box is left open afterwards.
  static Future<T> withBox<T, B>(
    String boxName,
    Future<T> Function(Box<B> box) operation, {
    HiveCipher? cipher,
  }) async => operation(await getBox<B>(boxName, cipher: cipher));
}
