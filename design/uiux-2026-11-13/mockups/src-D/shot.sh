#!/bin/zsh
# usage: shot.sh <file-without-ext> [only N]
cd "$(dirname "$0")/.."
CH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
UD=/private/tmp/claude-501/-Users-ziba-projects-zeebahealth-app/d2a78c77-c4c4-42eb-b3bd-d3ebc9872142/scratchpad/chrome-D
if [ -n "$2" ]; then
"$CH" --headless=new --disable-gpu --hide-scrollbars --blink-settings=preferredColorScheme=1 --window-size=390,${3:-844} --user-data-dir=$UD --screenshot=shots/$1-p$2.png "file://$PWD/$1.html?only=$2${4:+&long=1}" 2>/dev/null
else
"$CH" --headless=new --disable-gpu --hide-scrollbars --blink-settings=preferredColorScheme=1 --window-size=3000,1080 --user-data-dir=$UD --screenshot=shots/$1.png "file://$PWD/$1.html" 2>/dev/null
fi
