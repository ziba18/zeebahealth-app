// The words of her path and of the things she tracks, and the ways to its two pages.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../router/routes.dart';

void openPath(BuildContext context, {String from = 'Today'}) =>
    context.pushNamed(RouteNames.path_, queryParameters: {'from': from});

void openTracking(BuildContext context, {String from = 'Today'}) =>
    context.pushNamed(RouteNames.tracking, queryParameters: {'from': from});

/// What the path is about, as a heading: the problem she named first.
String pathTitle(PathPlan plan) => plan.main == null
    ? (plan.ownWords.isEmpty ? 'path.title' : 'path.about_own').tr()
    : 'path.about_${plan.main!.name}'.tr();

/// "tiredness", "low mood": the problem inside a sentence.
String focusWord(PathFocus f) => 'path.f_${f.name}'.tr();

/// "tiredness, pain and low mood".
String listWords(List<String> words) => words.length < 2
    ? words.join()
    : 'path.and'.tr(
        namedArgs: {
          'some': words.sublist(0, words.length - 1).join(', '),
          'last': words.last,
        },
      );

/// The name of something she tracks: the app's word, or her own.
String trackName(String id) =>
    ownTrackerName(id) ?? (id == painSubject ? 'path.pain' : 'path.t_$id').tr();

/// A list of them as one line of words: "Tiredness, coffee and tea, sleep". Her own words stay as she typed them.
String trackNames(List<String> ids) => [
  for (final (i, id) in ids.indexed)
    i == 0 || ownTrackerName(id) != null
        ? trackName(id)
        : trackName(id).toLowerCase(),
].join(', ');

/// One of its four answers (0 to 3).
String trackLevel(String id, int level) =>
    'path.l_${ownTrackerName(id) == null ? id : 'own'}_$level'.tr();

/// The words of one choice in the conversation.
String optionWords(PathQ q, String option) {
  final group = switch (q) {
    PathQ.main || PathQ.also => 'focus',
    PathQ.mainWhen || PathQ.alsoWhen => 'when',
    _ => q.name,
  };
  return 'path.o_${group}_${option.replaceAll(':', '_')}'.tr();
}

/// Her answer as she would read it back: her own words when she typed, else the choices.
String answerWords(PathQ q, PathAnswer a) => a.words.isNotEmpty
    ? a.words
    : a.picks.map((p) => optionWords(q, p)).join(', ');
