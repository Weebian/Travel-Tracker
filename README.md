# Travel journal

Track places, photos and trips.

- `index.html`: main version (host on any static host)
- `index-demo.html`: newer layout under review
- `claude-hosted/`: copy of the version hosted on claude.ai (needs Claude to sync)
- `setup.sql`, then `share.sql`: run once in the Supabase SQL Editor

## Setup
Fill in `SUPABASE_URL`, `SUPABASE_KEY` (publishable key only), `GOOGLE_KEY` or `GEOAPIFY_KEY` near the top of the script.
Restrict the Google key to your website before you push it anywhere public.

### Google Maps
Until `GOOGLE_KEY` is set the map uses OpenStreetMap. Setting it switches the map, address search and card photos to Google.

1. In Google Cloud, create a project and turn on billing.
2. Enable **Maps JavaScript API** and **Places API (New)**.
3. Create an API key. Restrict it to those two APIs and to your website address.
4. Paste it into `GOOGLE_KEY`.

### Sign-in emails
`index-demo.html` signs people in with an emailed link. Supabase's built-in mailer is only for testing, so connect a real one:

1. Supabase, Authentication: turn on custom SMTP and enter your mail provider's host, port, username and password. For a few dozen emails a year, a Gmail account with an app password (`smtp.gmail.com`, port 465) is enough.
2. Supabase, Authentication, URL Configuration: set the site URL and add the page's address to the redirect URLs.

The SMTP password belongs in Supabase only. Never put it in the HTML or this repo.
