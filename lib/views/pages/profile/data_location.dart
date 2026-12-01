// "Where your notes are kept" (Profile). Port of rn_legacy/constants/dataLocation.ts, word for word (strings in
// assets/locale/en-uk.json `profile`, `data_*`). Wording from Safety's where-your-data-is.md; every line is backed by
// evidence there. The server line lives in one place so it changes in one place if the API moves.
//
// NOTE (Flutter port, 1 Dec 2026): CLAUDE.md (24 Nov 2026) says the database is now Supabase `eu-west-2` (London)
// and the server is Google Cloud Run `europe-west2` (London), while these lines (carried over unchanged from RN)
// still say Ireland (EU) and the United States. The copy is the owner's to change: flagged, not edited.
import 'package:easy_localization/easy_localization.dart';

import '../../../utils/config.dart';

String get serverLine => 'profile.data_server'.tr();

List<String> get dataLines => [
  'profile.data_db'.tr(),
  serverLine,
  'profile.data_voice'.tr(),
  if (chatEnabled) 'profile.data_chat'.tr(),
  'profile.data_delete'.tr(),
];
