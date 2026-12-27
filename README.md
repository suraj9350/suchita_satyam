# Suchita & Satyam wedding invitation: handoff

A mobile-first, single-page wedding invitation. No framework and no build step: plain HTML, CSS and JavaScript.
**Main goal: collect RSVPs** (who is coming, which days, arrival date, rooms).

## Files
- `website/`: the finished site, ready for hosting. Paste the two Supabase values into `config.js`, then deploy this folder. Images and song are compressed for fast loading.
- `supabase-setup.sql`: creates the RSVP table and its security.

## Wedding details
- 3rd February 2027, Wednesday: Haldi 11:00 AM ("Wear yellow"), Sangeet 7:30 PM
- 4th February 2027, Thursday: Baraat 1:00 PM, Wedding 3:00 PM, Reception 7:00 PM
- Venue: Reshumrao Hotels, Bhopal, M.P. Map pin: https://maps.app.goo.gl/BZ12wxKzhJiHUD5z7
- All of this is in the `CONFIG` block near the top of the main script in `index.html`.

## Screens
Doors (tap "Open invitation", or they open after 6 seconds) > palace with names > countdown and lamps > 3rd February arch > 4th February arch > Bhopal arch > RSVP arch > "With love" finale with lamps and fireworks.

## Design decisions the owner has made
- One idea ties it together: painted Mughal archways (drawn in code by `archPath`) in mirrored flower gardens.
- One screen per swipe, using the phone's own scrolling (scroll-snap).
- Scroll button appears on the first two screens, RSVP button after that.
- Scroll and sound buttons use a glass effect from Figma settings: light -45 degrees at 80%, refraction 80, depth 20, dispersion 50, frost 4, splay 0. Chrome and Edge show it fully; Safari shows frost and light only.
- "Wear yellow" is a quiet line under Haldi, nothing more. No food question. Arrival dates are 2, 3 and 4 February only. No "add to calendar". No PIN code. No sample or dummy text.
- Sound is on by default. Browsers block it until the first tap.

## How the RSVP works
`send()` posts to `{url}/rest/v1/rpc/submit_rsvp` with the publishable key in the `apikey` header. Visitors can only call that one function; they cannot read, change or delete the table. One row per phone number (last 10 digits), so replying again updates the reply. If `config.js` is empty, guests see "RSVPs aren't connected yet" instead of a false thank-you.
Tested against a local Postgres 16 database, not yet on a real Supabase project.

## Still to do
1. Create a Supabase project in the owner's PERSONAL account (Mumbai, ap-south-1) and run `supabase-setup.sql`.
2. Put the project URL and publishable key (`sb_publishable_...`) in `website/config.js`. Never use a secret key.
3. Deploy `website` with https://vercel.com/drop. For later updates, drop the folder onto the same Vercel project.
4. Send one test RSVP from a phone, check the `rsvps` table, and delete the row.
5. Free Supabase projects pause after about a week with little activity. Open the dashboard every few days until the wedding.
6. Optional: replace the softer paintings with full-size exports from Figma file `2KwOxhr3132AM1ieQdHRrs` (nodes 17:2 marigold, 17:3 rose, 17:4 lotus, 17:5 dhol, 17:6 horse and elephant, 16:6 Bhopal). The current ones were scaled up from small previews.

## Before sharing publicly
- The heading font (Gelica) is a DEMO version, embedded in `index.html`. It needs a licence, or swap it for Fraunces, which is free and already the fallback.
- The song is a commercial recording and needs permission for public use.
- Not yet tested on a real phone or in Safari.
