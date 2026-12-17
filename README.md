# Daymark

**Your life, organized in one place.**

Daymark is a personal and household organizer for tasks, reminders, bills, subscriptions, renewals, and calendar events. It is being built for a Philippines-first launch with PHP and Asia/Manila defaults, while allowing regional preferences to be changed.

## Stack
- Next.js 16 App Router
- React 19 and TypeScript
- Tailwind CSS 4
- Supabase Auth, PostgreSQL, and Row Level Security

## Local development
Requires Node.js 22.13 or newer.
1. Run npm install.
2. Copy .env.example to .env.local.
3. Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY.
4. Apply all SQL files in supabase/migrations to a new Supabase project in order.
5. Run npm run dev.

Without Supabase configuration, the public landing page remains viewable and account actions are disabled. The signed-in app requires a real Supabase project.

## Security
Every Daymark record belongs to a space. RLS checks space membership in the database. The Auth trigger creates a personal space. Household membership requires the space owner's Household plan. Never expose service-role keys or store payment-card data.

This is an MVP foundation, not a production-ready financial service. Notification delivery, household invitations, complete calendar views, export/account deletion, payment processing, monitoring, backups, and live Supabase/browser tests remain incomplete. Plan prices are references only; checkout is not active.

See docs/DAYMARK_PRODUCT_SPEC.md.
