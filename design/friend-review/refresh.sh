#!/usr/bin/env bash
# Refresh the friends' sharing page after app changes (see README.md in this folder).
# 1. builds the web copy in sample mode (Sam, no login, no network)
# 2. deploys it to https://zeebahealth-preview.vercel.app (separate Vercel project; the website is untouched)
# 3. retakes the phone screenshots into shots/
# Then ask Claude to republish index.html to the SAME artifact URL (README.md has it).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="$(cd "$HERE/../.." && pwd)"
OUT="$HERE/.build"

cd "$APP"
rm -rf "$OUT"
EXPO_PUBLIC_DESIGN_PREVIEW=1 npx expo export --platform web --dev --output-dir "$OUT"

# Vercel never uploads folders named node_modules: move the fonts and fix their paths in the bundle.
mv "$OUT/assets/node_modules" "$OUT/assets/nm"
LC_ALL=C sed -i '' 's#assets/node_modules/#assets/nm/#g' "$OUT"/_expo/static/js/web/*.js
cp "$HERE/vercel.json" "$OUT/vercel.json"

cd "$OUT"
vercel link --yes --project zeebahealth-preview >/dev/null
vercel deploy --prod --yes

cd "$HERE"
rm -f shots/*.png
node shoot.mjs https://zeebahealth-preview.vercel.app shots \
  01-welcome /welcome 02-today /today 03-chat /today/chat 04-evidence /timeline \
  05-entry /timeline/entry/seed-symptom-3 06-doctor /doctor 07-show /doctor/show \
  13-questions /doctor/questions 14-learn-endo /doctor/learn/endometriosis 15-learn-options /doctor/learn/next-steps \
  08-treatments /profile/records/medicines 09-treatment-new /profile/records/medicines/new \
  10-appt /profile/records/appointments/seed-appointment-1 11-appt-new /profile/records/appointments/new \
  12-profile /profile
python3 - <<'EOF'
from PIL import Image
import glob, os
for f in sorted(glob.glob('shots/*.png')):
    Image.open(f).convert('RGB').save(f[:-4] + '.jpg', quality=82, optimize=True)
    os.remove(f)
EOF
python3 -I "$HERE/inline.py"
echo "Done. Now ask Claude: republish design/friend-review/published.html to the friends' page."
