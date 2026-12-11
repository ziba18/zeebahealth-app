// App-wide. "About you" (11 Dec 2026): which life stage she is in, her gender and her age group, asked once in
// onboarding (one screen, every answer optional) and changeable in Profile → Settings.
//
// Kept on this phone only (pref [PrefKeys.about]), like her focus areas: nothing here is sent to the server or
// printed in the report. A life stage such as pregnancy is health information, so sending or storing it on the
// server would first need the consent wording, privacy page, DPIA and CONSENT_VERSION changed in the same
// change (CLAUDE.md). The answers are forgotten when the account on this phone changes or signs out.
//
// The app never acts on them medically: no advice, no prediction, nothing about conceiving or pregnancy.
import 'dart:async';
import 'dart:convert';

import 'package:zeeba_shared/zeeba_shared.dart';

import 'user_bloc.dart';

/// Stored values (English, saved as written; the labels shown come from the locale file).
const lifeStages = [
  'Puberty',
  'Trying to conceive',
  'Pregnancy',
  'Perimenopause',
  'Menopause',
  'Other',
];
const genders = ['Woman', 'Man', 'Non-binary', 'Other', 'Prefer not to say'];

/// From 16: the consent screen already asks her to confirm she is 16 or over.
const ageGroups = ['16–17', '18–24', '25–34', '35–44', '45–54', '55+'];

/// Locale key suffix for a stored value ("Trying to conceive" → `trying_to_conceive`).
String aboutKey(String value) => value
    .toLowerCase()
    .replaceAll('–', '_')
    .replaceAll('+', '_plus')
    .replaceAll(RegExp(r'[^a-z0-9_]+'), '_');

class AboutBloc extends BaseBloc {
  AboutBloc(super.dataManager, this._user) {
    _owner = _user.user?.id;
    _user.addListener(_onUser);
    try {
      final v = dataManager.pref(PrefKeys.about);
      if (v != null && v.isNotEmpty) {
        final m = jsonDecode(v);
        if (m is Map) {
          lifeStage = _known(m['lifeStage'], lifeStages);
          gender = _known(m['gender'], genders);
          ageGroup = _known(m['ageGroup'], ageGroups);
        }
      }
    } catch (_) {}
  }

  final UserBloc _user;
  String? _owner;

  String? lifeStage;
  String? gender;
  String? ageGroup;

  bool get isEmpty => lifeStage == null && gender == null && ageGroup == null;

  static String? _known(Object? v, List<String> allowed) =>
      v is String && allowed.contains(v) ? v : null;

  // A different person on this phone never sees the last one's answers.
  void _onUser() {
    final id = _user.user?.id;
    if (id == _owner) return;
    final had = _owner != null;
    _owner = id;
    if (had && !isEmpty) set();
  }

  /// Saves the three answers (null = not answered).
  void set({String? lifeStage, String? gender, String? ageGroup}) {
    this.lifeStage = _known(lifeStage, lifeStages);
    this.gender = _known(gender, genders);
    this.ageGroup = _known(ageGroup, ageGroups);
    notify();
    unawaited(
      dataManager
          .setPref(
            PrefKeys.about,
            isEmpty
                ? null
                : jsonEncode({
                    'lifeStage': this.lifeStage,
                    'gender': this.gender,
                    'ageGroup': this.ageGroup,
                  }),
          )
          .catchError((_) {}),
    );
  }

  @override
  void dispose() {
    _user.removeListener(_onUser);
    super.dispose();
  }
}
