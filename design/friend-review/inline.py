# Builds published.html: index.html with every screenshot embedded, so friends' browsers
# never need to fetch shots/ separately (those separate files did not load for shared viewers, 19 Nov).
import base64, glob, json, os
here = os.path.dirname(os.path.abspath(__file__))
imgs = {os.path.basename(f)[:-4]: 'data:image/jpeg;base64,' + base64.b64encode(open(f, 'rb').read()).decode()
        for f in sorted(glob.glob(os.path.join(here, 'shots', '*.jpg')))}
html = open(os.path.join(here, 'index.html')).read()
tag = '<script>window.IMG=' + json.dumps(imgs) + ';</script>\n'
i = html.index('<script')
open(os.path.join(here, 'published.html'), 'w').write(html[:i] + tag + html[i:])
print(len(imgs), 'images,', os.path.getsize(os.path.join(here, 'published.html')) // 1024, 'KB')
