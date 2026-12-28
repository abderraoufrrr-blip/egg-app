# EGG
EGG is a mobile-first social app starter with Arabic RTL UI, Supabase Auth, unique usernames, posts, and row-level security.

## Current status
- Frontend and database schema are committed.
- A Supabase project is still required to enable cloud accounts and shared posts.
- Owner role must be assigned once by the project owner in the Supabase SQL Editor.
- This is an initial foundation, not yet a fully launched production social network.

## Setup
1. Create a Supabase project.
2. Open SQL Editor and run all contents of `supabase/schema.sql`.
3. In Project Settings → API, copy the Project URL and anon/public key.
4. Open the deployed EGG site and paste those two values into the connection panel.
5. Create your account. Confirm your email if Supabase asks.
6. In Supabase Authentication → Users, copy your own user UUID. Run:
   `update public.profiles set role = 'owner' where id = 'YOUR-UUID';`
7. Refresh EGG. The owner panel marker will appear.

## Deploy
Enable GitHub Pages for the `main` branch, root folder. The site is a static PWA-ready web app.
