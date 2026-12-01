import re, sys
src = open(sys.argv[1]).read()
items = re.findall(r'export const (\w+) = String\.raw`(.*?)`;\n', src, re.S)
names = [n for n, _ in items]
print(names, file=sys.stderr)
def camel(n):  # BODY_SRC -> bodySrc
    parts = n.lower().split('_'); return parts[0] + ''.join(p.title() for p in parts[1:])
out = ["// GENERATED from rn_legacy/lib/urgentPatterns.generated.ts by a throwaway conversion script (Flutter port,",
       "// 30 Nov 2026). Do not hand-edit: every pattern is copied byte for byte.",
       "//",
       "// Where the patterns come from: the RN file says it is GENERATED from backend/app/services/output_guard.py (the",
       "// regex sources of the emergency / self-harm lists and the negation, past-tense, third-person and resolved",
       "// checks), \"Regenerate with `python scripts_gen_urgent.py` in backend/\". That generator script is NOT in this",
       "// repo (checked 30 Nov 2026: no scripts_gen_urgent.py under backend/ or scripts/). To update: regenerate the RN",
       "// file from output_guard.py (or copy the regex sources from it), then re-run the conversion so this file matches.",
       "//",
       "// These are JavaScript regex sources. Dart's RegExp uses the same engine semantics (irregexp on the VM, the",
       "// browser's own RegExp on web), including lookbehind, \\b on ASCII word characters and identity escapes such",
       "// as \\' — see urgent_wording.dart for the flags. Raw strings, so no escaping was changed.",
       "// ignore_for_file: lines_longer_than_80_chars",
       ""]
for n, body in items:
    assert "'''" not in body and not body.endswith("'"), n
    assert '${' not in body
    out.append(f"const {camel(n)} = r'''{body}''';")
    out.append("")
open(sys.argv[2], 'w').write("\n".join(out))
