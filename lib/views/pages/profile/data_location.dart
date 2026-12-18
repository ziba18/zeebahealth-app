// "Where your notes are kept" (Profile). Strings in assets/locale/en-uk.json `profile`, `data_*`. The server line
// lives in one place so it changes in one place if the API moves.
//
// 18 Dec 2026: the two location lines now say London, to match the app's own privacy page
// (backend/app/routers/legal.py: database at Supabase in London, server on Google Cloud Run in London, since the
// move of 24 Nov 2026). Until then they still said Ireland (EU) and the United States, carried over from the old
// app. If the database or the server moves, change these lines and the privacy page in the same change.
import 'package:easy_localization/easy_localization.dart';

import '../../../utils/config.dart';

String get serverLine => 'profile.data_server'.tr();

List<String> get dataLines => [
  'profile.data_db'.tr(),
  serverLine,
  'profile.data_voice'.tr(),
  // Not in the design preview: chat is switched on there for reviewers, but no page leads to it, so the
  // card named a provider for something she cannot find.
  if (chatEnabled && !isPreview) 'profile.data_chat'.tr(),
  'profile.data_delete'.tr(),
];
