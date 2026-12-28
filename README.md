# Travel journal

Track places, photos and trips.

- `index.html`: main version (host on any static host)
- `index-demo.html`: newer layout under review
- `claude-hosted/`: copy of the version hosted on claude.ai (needs Claude to sync)
- `setup.sql`, then `share.sql`: run once in the Supabase SQL Editor

## Setup
Fill in `SUPABASE_URL`, `SUPABASE_KEY` (publishable key only), `GOOGLE_KEY` or `GEOAPIFY_KEY` near the top of the script.
Restrict the Google key to your website before you push it anywhere public.
