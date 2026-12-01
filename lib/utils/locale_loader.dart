// easy_localization loader that reads one JSON file per feature (assets/locale/<lang>/<feature>.json) and
// nests each under its file name, so `'today.title'.tr()` reads `title` from en/today.json. One file per
// feature keeps translations easy to find and lets features be edited without touching a shared file.
import 'dart:convert';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';

class FeatureFilesLoader extends AssetLoader {
  const FeatureFilesLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final prefix = '$path/${locale.languageCode}/';
    final out = <String, dynamic>{};
    for (final asset in manifest.listAssets().where(
      (a) => a.startsWith(prefix) && a.endsWith('.json'),
    )) {
      final name = asset.substring(
        prefix.length,
        asset.length - '.json'.length,
      );
      out[name] = jsonDecode(await rootBundle.loadString(asset));
    }
    return out;
  }
}
