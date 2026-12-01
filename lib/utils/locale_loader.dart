// The app speaks British English only: every string is in assets/locale/en-uk.json, one top-level section per
// feature, so `'today.title'.tr()` reads `title` from the `today` section.
import 'dart:convert';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';

/// The one locale. GB is the ISO region code for the United Kingdom; the file is named en-uk as the owner asked.
const appLocale = Locale('en', 'GB');

const localeFile = 'en-uk.json';

class UkEnglishLoader extends AssetLoader {
  const UkEnglishLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(await rootBundle.loadString('$path/$localeFile'))
          as Map<String, dynamic>;
}
