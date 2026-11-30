#!/bin/zsh
# usage: shot.sh NAME [only]
cd /Users/ziba/projects/zeebahealth-app/design/uiux-2026-11-13/mockups
python3 _src-C/build.py $1
C="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
U=/private/tmp/claude-501/-Users-ziba-projects-zeebahealth-app/d2a78c77-c4c4-42eb-b3bd-d3ebc9872142/scratchpad/chrome-C
"$C" --headless=new --disable-gpu --hide-scrollbars --blink-settings=preferredColorScheme=1 --window-size=3000,1080 --user-data-dir=$U --screenshot=shots/$1.png "file://$PWD/$1.html" 2>/dev/null
S=/private/tmp/claude-501/-Users-ziba-projects-zeebahealth-app/d2a78c77-c4c4-42eb-b3bd-d3ebc9872142/scratchpad
sips -c 1080 1500 --cropOffset 1 1 shots/$1.png --out $S/$1-a.png >/dev/null
sips -c 1080 1500 --cropOffset 0 1500 shots/$1.png --out $S/$1-b.png >/dev/null
