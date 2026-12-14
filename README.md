# Marpul Baloxh
A React + Vite frontend, Express API and Supabase-ready database foundation for a movie/series discovery and licensed-streaming platform.

## Included in this first build
- Responsive dark cinematic homepage and media shelves.
- Live TMDB endpoints for trending, popular, top-rated, series, upcoming and title detail.
- Express API keeps the TMDB key on the server.
- Admin content-entry screen with movie/series/episode file upload, poster upload, or authorized video URL.
- Supabase schema for profiles, roles, catalog, watchlists and playback progress, plus RLS policies.

## Requirements
- Node.js 20+
- TMDB API key (create an account at https://www.themoviedb.org/ and request an API key in account settings).
- Supabase project (https://supabase.com/).

## Run locally
1. Copy `server/.env.example` to `server/.env` and set `TMDB_API_KEY`, `CLIENT_ORIGIN`, and Supabase server credentials as needed.
2. Copy `client/.env.example` to `client/.env` and set your Supabase project URL and anon key.
3. In the project root run `npm install`, then `npm --prefix server install` and `npm --prefix client install`.
4. Run `npm run dev`. Frontend: http://localhost:5173; API: http://localhost:4000/api/health.
5. In Supabase SQL Editor run `supabase/schema.sql`.
6. Create a **private** Storage bucket named `media`.
7. Create a user account in Supabase Auth, then manually promote its UUID using the final SQL statement in `schema.sql`.

## Upload/storage notes
The admin upload page writes catalog records and private Storage object paths to the `media` bucket (not public URLs). For production playback, do not expose permanent public video URLs. Implement server-generated short-lived signed URLs, file-size/type validation, malware scanning, transcoding, HLS packaging, CDN delivery and upload quotas. Supabase Storage limits depend on your plan. Large feature films generally belong in dedicated object storage/video infrastructure. The current upload component is a foundation, not a complete transcoding pipeline.

## Important security setup
- Never put `SUPABASE_SERVICE_ROLE_KEY` or TMDB secrets in `client/.env` or any `VITE_` variable.
- RLS is enabled in the SQL schema. The initial administrator must be added manually by a trusted project owner.
- The admin UI is not a substitute for server-side authorization. Before public production launch, route catalog writes and signed playback through a backend that validates the user's Supabase JWT and checks `is_admin()` server-side. Review all storage policies and use signed URLs for playback.
- Only upload and stream content you own or are licensed to distribute.

## Deployment outline
- Frontend: deploy `client` to Netlify; build command `npm run build` (from client directory), publish directory `dist`; set `VITE_API_URL`, `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`.
- Backend: deploy `server` to Render, Railway, Fly.io or similar; set `PORT`, `CLIENT_ORIGIN`, `TMDB_API_KEY`, `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` as server secrets.
- Database/storage: Supabase; apply schema and configure private bucket policies.

## Current implementation status
This is a runnable foundation, not a fully audited production streaming service. Authentication screens, complete search/filter UI, watchlist actions, signed playback/player, season/episode management, admin CRUD, upload processing, analytics, sitemap and end-to-end QA remain to be implemented before launch. The admin page intentionally saves content as unpublished drafts.
