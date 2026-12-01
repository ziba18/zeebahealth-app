// The fixed 999 / 111 line under a free-text field, shown on the phone with no network when the words look
// urgent (same lists as the capture sheet; see shared domain/urgent/urgent_wording.dart). Never says what is
// wrong. Port of rn_legacy/components/zeeba/UrgentNote.tsx.
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../kit/kit.dart';

/// [text] may be one string or every text value of a record (see [textOf]); empty or ordinary text renders nothing.
class UrgentNote extends StatelessWidget {
  const UrgentNote({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final line = urgentSignpost(text);
    if (line == null) return const SizedBox.shrink();
    return ZCard(
      tone: CardTone.sunken,
      child: Semantics(liveRegion: true, child: Txt(line)),
    );
  }
}

/// Joins the string values of a record so one banner covers all its text fields.
String textOf(RecordData d) => d.toJson().values.whereType<String>().join('. ');
