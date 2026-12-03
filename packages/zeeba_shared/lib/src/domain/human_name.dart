// Port of rn_legacy/lib/humanName.ts.
//
// Treat null/empty as missing. Treat strings that contain dots/underscores/
// digits, or look like a UUID/hex blob or vowel-less token, as machine-
// generated (Supabase's auto-generated handle, Apple's private-relay `sub`,
// etc.) so callers know to prompt the user for a real name instead of
// greeting them with something like "zjj7zv89nt".
final _dotUnderscore = RegExp(r'[._]');
final _digit = RegExp(r'\d');
final _hexBlob = RegExp(r'^[0-9a-f-]{16,}$', caseSensitive: false);
final _space = RegExp(r'\s');
final _vowel = RegExp('[aeiou]', caseSensitive: false);

bool isHumanName(String? n) {
  if (n == null || n.isEmpty) return false;
  final v = n.trim();
  if (v.isEmpty || v.length > 60) return false;
  if (_dotUnderscore.hasMatch(v)) return false;
  if (_digit.hasMatch(v)) return false;
  if (_hexBlob.hasMatch(v.replaceAll(_space, ''))) return false;
  // A single lowercase token with no vowels reads as a random handle, not a name.
  if (!_space.hasMatch(v) &&
      v == v.toLowerCase() &&
      v.length >= 6 &&
      !_vowel.hasMatch(v)) {
    return false;
  }
  return true;
}
