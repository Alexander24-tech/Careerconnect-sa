# CareerConnect SA

A responsive South African career-opportunity platform starter.

## Included in this project

- Responsive public homepage
- Opportunity cards with keyword, type and province filters
- Sample/demo opportunity data (clearly illustrative, not real vacancies)
- Demo registration and login stored locally in the current browser
- Seeker/employer account role selection
- Demo dashboard, profile form, saved opportunities and application tracker
- Employer opportunity submission preview
- Supabase integration hooks for real authentication
- SQL schema with Row Level Security policies
- Netlify deployment configuration

## Important: demo mode vs real platform

The website runs immediately in **demo mode**. In demo mode, accounts, saved opportunities, applications, profile details and submitted listings are stored only in the browser's local storage. They are not secure production accounts, are not shared between devices, and are not visible to an administrator. Sample opportunity listings are fictional examples.

To enable real accounts and shared database records:

1. Create a Supabase project at https://supabase.com.
2. Open the SQL Editor and run `supabase/schema.sql`.
3. Copy your Project URL and anon/public key from Project Settings → API.
4. In `app.js`, set `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
5. Configure Supabase Authentication → URL Configuration with your deployed site URL and local development URL.
6. Test registration, email confirmation, login and access policies before inviting users.

Never put a Supabase `service_role` key in browser code. Never commit secrets to GitHub.

## Run locally

You can open `index.html` directly for a quick preview. For a local server, use VS Code Live Server or:

```bash
python -m http.server 8000
```

Then visit http://localhost:8000.

## Deploy to Netlify

1. Push this project to a GitHub repository.
2. In Netlify, choose Add new site → Import an existing project.
3. Connect the repository.
4. Build command: leave blank.
5. Publish directory: `.`.
6. Deploy.
7. Add the deployed domain to Supabase Auth URL configuration.

`netlify.toml` includes basic security headers and clean URL fallback.

## Before public launch

This is a foundation, not a finished regulated recruitment service. Before launch:
- Complete and test the Supabase data flows and RLS policies.
- Add admin-only moderation screens and server-side role assignment.
- Verify every employer and opportunity before publishing.
- Add secure CV file storage with private buckets and signed URLs.
- Add privacy notice, terms, POPIA processes, data retention and account deletion.
- Add spam/rate limiting, abuse reporting, backups and monitoring.
- Do not promise employment or charge candidates to apply.
- Replace all demo listings with verified opportunities and source links.

## Suggested build sequence

1. Deploy the public site.
2. Connect Supabase authentication and profiles.
3. Implement database-backed opportunities and employer submissions.
4. Implement admin moderation with server-side authorization.
5. Implement applications and secure CV uploads.
6. Add payments only after validating demand.
