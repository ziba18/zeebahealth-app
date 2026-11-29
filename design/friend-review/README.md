# Friends' sharing page (the standard one, keep the same link)

**Comment page:** https://claude.ai/artifact/3LtgodBRe84RHPHZbSuSHv
Real phone screenshots of the app with Sam's sample data. Friends click a spot to comment; comment mode ends after
sending, on Esc, or with "Done commenting". Private until the owner shares it from the page's Share menu.

**Working copy to tap around:** https://zeebahealth-preview.vercel.app (Vercel project `zeebahealth-preview`).

Always update these two in place. Never publish a new artifact for friends: republish to the URL above.

## Files
- `index.html`: the page. Screen names and hints are in the `S` list in its script; images in `shots/`, in the same order as `FILES`.
- `shots/`: the screenshots (390×844 at 2×, light mode).
- `shoot.mjs`: takes the screenshots through the Chrome DevTools protocol (headless Chrome won't go below ~500px wide).
- `refresh.sh`: rebuilds the web copy, deploys it, retakes the screenshots.
- `vercel.json`: page-link rewrite for the web copy.

## To update after app changes
1. `bash design/friend-review/refresh.sh`
2. `python3 design/friend-review/inline.py` (builds `published.html` with the screenshots built in)
3. Ask Claude to republish `design/friend-review/published.html` to the URL above (keep the comments capability).
   Publish `published.html`, not `index.html`: separate `shots/` files did not load for friends (19 Nov).
To add or remove a screen: change the `S` and `FILES` lists in `index.html` and the list in `refresh.sh` together.

## Gotchas
- Preview mode only works in a dev bundle (`IS_PREVIEW` needs `__DEV__`), hence `expo export --dev`.
- Vercel skips `node_modules` folders, so the fonts move to `assets/nm/` (done by `refresh.sh`); without it the app stays blank.
- Comments: old threads anchored to a spot that no longer exists show in claude.ai's comment list instead of on a screen.
