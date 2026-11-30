#!/bin/zsh
# usage (from anywhere): _src-A/build.sh <file-stem> [phones] [query]
#   builds ../<stem>.html from <stem>.src.html + common.js + symbols.html + ../shared/body-figure-v2.svg.html
#   no second argument: renders the whole row to ../shots/<stem>.png
#   phones "3,5": renders those phones alone to ../shots/A-close/<stem>-p3.png ; query e.g. "side=back" is added to the URL
D=${0:A:h}; M=${D:h}
PROFILE=/private/tmp/claude-501/-Users-ziba-projects-zeebahealth-app/d2a78c77-c4c4-42eb-b3bd-d3ebc9872142/scratchpad/chrome-A
python3 - "$D" "$M" "$1" <<'PY'
import sys, re, json, os
D, M, stem = sys.argv[1:4]
src = open(os.path.join(D, stem + '.src.html')).read(); js = open(os.path.join(D, 'common.js')).read()
sym = open(os.path.join(D, 'symbols.html')).read()
assert '/*COMMON_JS*/' in src
sh = open(os.path.join(M, 'shared', 'body-figure-v2.svg.html')).read()
sh = re.sub(r'<!--.*?-->', '', sh, flags=re.S)
fg = re.findall(r'<figure.*?</figure>', sh, flags=re.S); assert len(fg) == 4, len(fg)
css = re.search(r'<style>(.*?)</style>', sh, flags=re.S).group(1)
js = js.replace('/*FIG*/', json.dumps({'css': css, 'wf': fg[0], 'wb': fg[1], 'cf': fg[2], 'cb': fg[3]}).replace('</', '<\\/'))
open(os.path.join(M, stem + '.html'), 'w').write(src.replace('/*COMMON_JS*/', js).replace('<!--SYMBOLS-->', sym))
PY
cd "$M"; mkdir -p shots/A-close
C="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
if [ -n "$2" ]; then
  for n in ${(s:,:)2}; do
    "$C" --headless=new --disable-gpu --hide-scrollbars --blink-settings=preferredColorScheme=1 --window-size=430,900 --user-data-dir=$PROFILE --screenshot=shots/A-close/$1-p$n${3:+-$3}.png "file://$PWD/$1.html?only=$n${3:+&$3}" 2>/dev/null
  done
else
  "$C" --headless=new --disable-gpu --hide-scrollbars --blink-settings=preferredColorScheme=1 --window-size=3000,1080 --user-data-dir=$PROFILE --screenshot=shots/$1.png "file://$PWD/$1.html" 2>/dev/null
fi
echo done
