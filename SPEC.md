# SPEC.md — Book Clubs Platform

**Single source of truth** for product scope, features, and pre-code decisions —
feature work targets what is locked here. Architecture rationale lives in
[`ARCHITECTURE.md`](./ARCHITECTURE.md) and [`docs/adr/`](./docs/adr/).

## Goals (MVP)

A dedicated workspace for online book clubs to collaboratively choose and track reads.

- **Auth** — sign in with Google OAuth (via Supabase Auth).
- **Clubs** — create public and private clubs; owner/moderator/member roles;
  per-club settings (visibility, library enabled/disabled).
- **Shared library** — members suggest books (title, author, Goodreads URL);
  books displayed in insertion order with popularity and average rating.
- **Popularity votes** — one vote per user per book, removable; popularity = vote
  count, independent of poll voting.
- **Selection polls** — owners/moderators create polls (≤10 options, end date);
  members vote for multiple options; on expiry the winner is chosen automatically
  with a **deterministic tie-break**: (1) most poll votes → (2) higher library
  popularity → (3) most recently added to the library.
- **Current book + completion lifecycle** — exactly one Current Selection per club;
  owners/moderators select it (directly or via a finished poll) and later mark it
  Completed. Book lifecycle status: `Available → Current Selection → Completed`.
- **Reading statuses** — per member, per current book: `Not Started`, `Reading`,
  `Finished`; club header shows counts reading/finished.
- **Book ratings** — optional 1–5 star rating prompted on finishing; one per
  user per book, editable; average shown in the library table.
- **Announcements** — owners/moderators publish title/content/author/date to the
  club page.
- **PWA** — installable, mobile-friendly.
- **Ukrainian UI** — complete Ukrainian localization of all user-facing copy.

## Non-goals (explicitly out of scope)

- Book reviews / written critiques.
- Goodreads-style cataloging (we link to Goodreads; we don't catalog).
- Analytics or reporting dashboards.
- Social networking (following, feeds, DMs).
- Email notifications (none planned, ever).
- **In-app notifications** — a *future* feature, **not in the MVP**. The
  architecture must stay ready for it (a `notifications` feature can be added per
  layer later), but **no folders or code** are created for it now.

## Technical decisions

### Stack
- **Frontend:** Next.js (App Router), TypeScript, Tailwind CSS, shadcn/ui.
- **Backend:** Supabase — Auth, PostgreSQL, RLS, Storage, API layer.
- **Auth:** Supabase Auth + Google OAuth (OAuth client configured in the Supabase
  dashboard, not in env vars).
- **Hosting:** Vercel (frontend), Supabase (backend + DB).

### Architecture
- **Clean Architecture** with the inward-only dependency rule (see `ARCHITECTURE.md`,
  `CLAUDE.md`, ADR-0001).
- **Feature-first layering:** each of the four layers (`domain`, `application`,
  `infrastructure`, `presentation`) is split by feature (`auth`, `clubs`, `library`,
  `polls`, `reading`, `announcements`, `shared`).
- **Repository ports in `domain`**, **Supabase adapters in `infrastructure`**.
  Supabase-generated types are confined to `infrastructure`.
- **Deferred `src/app/` placement.** No Next.js router folder is created in this
  scaffold step (it would be an empty stub with no Next.js installed). At Next.js
  bootstrap, the App Router becomes `src/app/`, acting as the thin entry into the
  presentation layer. Decision recorded in ADR-0001; trivially reversible.

### Key business invariants (must be enforceable in `domain`/`application`, unit-testable)
- **One Current Selection per club** at any time; a new selection requires the
  previous Current Selection to be marked Completed first.
- **No duplicate reading** — a Completed book can never be re-selected or re-polled.
- **Poll eligibility = `Available` only.** `Current Selection` and `Completed`
  books are excluded from polls automatically.
- **Deletion restrictions** — books with status `Current Selection` or `Completed`
  cannot be deleted (protects history/integrity); `Available` books may be deleted.
- **Deterministic poll resolution** — the three-step tie-break above always yields
  a single winner.

## Acceptance criteria (MVP success)

The MVP is successful if users can:

1. Sign in with Google.
2. Create public and private clubs.
3. Manage club roles.
4. Enable and disable club libraries.
5. Add books to a club library.
6. Vote for books in the library.
7. Create book selection polls.
8. Automatically determine winning books.
9. Select current club books.
10. Complete books and maintain reading history.
11. Update reading statuses.
12. Publish announcements.
13. Use the application as a mobile-friendly PWA.
