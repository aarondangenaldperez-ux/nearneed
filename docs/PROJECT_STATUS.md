# Daymark project status

**Branch:** daymark-conversion  
**State:** MVP implementation in progress; not production-ready

## Implemented
- Daymark landing page and responsive application shell.
- Supabase email/password sign-up, sign-in, confirmation, and sign-out.
- Automatic personal-space creation and backfill for existing accounts.
- Overview with open tasks, unpaid bills, active subscriptions, and upcoming dates.
- Task creation and completion.
- Calendar event and recurring reminder creation.
- Bill tracking and mark-paid action.
- Subscription and free-trial tracking.
- Currency, timezone, and date-format preferences.
- Space-based RLS and a database guard requiring the Household plan before another member can join a space.
- CI migration and cross-user isolation test additions.

## Not yet implemented or verified
- Live Supabase integration and browser/device testing.
- Actual notification delivery (email, push, or scheduled jobs).
- Full month/week/day calendar views and editing/deletion flows.
- Household invitations, role management UI, and collaboration controls.
- Data export and account deletion.
- Billing provider, webhook verification, and automatic plan changes.
- Exact Plus/Free/Household quotas; these are not invented in this implementation.
- Production hosting, backups, monitoring, accessibility audit, and browser E2E tests.

## Important
The GitHub repository is public. Do not commit credentials, private customer data, or sensitive business information. The Supabase service-role key is not required by the application and must never be exposed in a NEXT_PUBLIC variable. Passing CI validates only automated checks, not a live deployment or production readiness.
