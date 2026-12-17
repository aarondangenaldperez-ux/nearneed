# Daymark product specification

**Tagline:** Your life, organized in one place.  
**Initial market:** Philippines  
**Defaults:** PHP, en-PH, Asia/Manila

## Product direction
Daymark is a personal and household organizer. It brings everyday responsibilities into one place: tasks, reminders, bills, subscriptions and renewals, appointments, and selected shared household responsibilities. The product should reduce mental clutter without becoming a complicated project-management tool.

## Core navigation
- Overview: upcoming responsibilities and at-a-glance summaries.
- Tasks: task title, notes, priority, due date, and completion state.
- Calendar & reminders: calendar events and recurring reminders.
- Bills: amount, currency, due date, paid/unpaid status, and recurrence.
- Subscriptions: renewal date, billing cycle, amount, and free-trial end date.
- Settings: currency, timezone, and date format.

## Design direction
Warm off-white application background, white surfaces, navy/charcoal typography, muted indigo accents, subtle borders and restrained shadows. Desktop uses a sidebar and top bar. Mobile uses a compact header and bottom navigation. Avoid emoji navigation and unnecessary decoration.

## Data and security
Personal records belong to a space. Every Daymark table has RLS. A user's default personal space is created by the Auth trigger, and existing profiles are backfilled during migration. Space membership is the authorization boundary for shared records. Household membership inserts are rejected unless the space owner's profile has the Household plan. Preferences and notifications remain user-scoped. The database, not just the UI, enforces access.

The service-role key is not used by this application. Keep Supabase URL and publishable key in environment variables. Data export/deletion and production notification delivery remain future work.

## Plans and billing
Reference prices: Free ₱0, Plus ₱99/month, Household ₱199/month. No payment processor or checkout is implemented. No fake payment success is shown. Plan changes are administrator-managed until billing is implemented. Household sharing is database-gated by the owner profile's Household plan. Exact feature quotas and Plus entitlements remain intentionally unconfigured rather than inventing limits.

## Delivery status
The branch contains the Daymark MVP foundation: landing page, auth entry, dashboard, tasks, reminders/events, bills, subscriptions, regional preferences, Supabase schema, and RLS. Live Supabase setup, actual notification delivery, full month/week/day calendar views, household invitation UX, export/account deletion, billing, and browser E2E tests remain to be completed.
