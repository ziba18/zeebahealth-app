// Port of rn_legacy/lib/chatPayload.ts.
// What the AI sees for one chat message: her words, plus a note that something was attached.
// Never the file and never its name (a filename can carry names or clinical details).
const maxContent = 2000;

/// 'image' | 'file'
typedef AttachmentKind = String;

/// `attachments` = the kinds of what she attached, in order.
String contentOf(String text, {List<AttachmentKind> attachments = const []}) {
  final notes = attachments.map(
    (k) => k == 'image' ? '[Attached a photo]' : '[Attached a file]',
  );
  final s = [text.trim(), ...notes].where((x) => x.isNotEmpty).join('\n');
  return s.length > maxContent ? s.substring(0, maxContent) : s;
}
