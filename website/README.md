# Website (zeebahealth.com)

Plain HTML, no build step. Hosted on Vercel (project settings and DNS for `zeebahealth.com` are in the owner's
Vercel account).

- `index.html`: home page, waitlist form and the web evidence-report flow.
- `evidence-sheet/`: printable evidence sheet (`/sheet` redirects here).
- `support/`: support page.
- `vercel.json`: clean URLs, redirects, headers.
- `database.sql`: the two tables and three functions the pages call in Supabase. They are not part of the
  server's migrations.

The pages call Supabase with the project's **publishable** key, which is meant to be public. The privacy page is
served by the API server (`backend/app/routers/legal.py`), not from here.

Deploy: `vercel --prod` from this folder, after linking it to the existing Vercel project (`vercel link`).
Until 30 Nov 2026 the working copy lived outside git in `~/projects/zeebahealth-site` on the owner's Mac.
