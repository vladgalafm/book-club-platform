# ADR-0001: Initial architecture & project setup

- **Status:** Accepted
- **Date:** 2026-06-09

## Context

Book Clubs Platform is a solo-developer MVP targeting ~2 months of part-time work
(see [`SPEC.md`](../../SPEC.md)). Although
the surface looks CRUD-like, the product's value *is* its business rules: one
Current Selection per club, no re-reading a Completed book, poll eligibility limited
to `Available` books, deletion restrictions, and a deterministic three-step poll
tie-break. These invariants must be reliable and cheap to test.

The backend is Supabase (Auth, Postgres, RLS, Storage). We need an organization that
keeps those rules from fusing to Supabase, while not over-engineering a one-person
project. Three candidates were considered: **Layered** (UI → Business → Data;
simplest, fastest to start), **Clean** (center isolated from infrastructure,
dependencies point inward only), and **Hexagonal** (Ports & Adapters; explicit
input/driving and output/driven ports). Each is weighed in *Alternatives considered*
below.

## Decision

1. **Clean Architecture** with an inward-only dependency rule
   (`presentation → application → domain`; `infrastructure → application/domain`;
   `domain` depends on nothing). Repository **ports** are declared in `domain`;
   Supabase **adapters** implement them in `infrastructure`. Supabase-generated
   types are confined to `infrastructure`.
2. **Feature-first layering.** Every layer is subdivided by feature
   (`auth`, `clubs`, `library`, `polls`, `reading`, `announcements`, `shared`)
   rather than by technical type.
3. **Supabase** as the backend (Auth + Google OAuth, Postgres, RLS, Storage),
   Vercel for hosting the Next.js frontend.
4. **Deferred `src/app/` placement.** This scaffold step creates no Next.js router
   folder. At Next.js bootstrap the App Router will live at `src/app/` as the thin
   presentation entry point. Recording the decision now (here and in
   [`ARCHITECTURE.md`](../../ARCHITECTURE.md)) avoids a misleading empty stub while
   keeping the intent explicit; the change is trivially reversible (`git mv`).

## Consequences

**Positive**
- Business rules live in `domain`/`application` as pure TypeScript and are
  unit-testable with no database or browser — directly protecting the invariants above.
- Supabase is swappable/mockable behind ports; RLS and persistence concerns stay out
  of the core.
- Feature-first layout keeps a capability's pieces together, so feature work drops
  into predictable places and the future `notifications` feature slots in cleanly.

**Negative / trade-offs**
- More upfront structure and indirection (ports + adapters + use cases) than a plain
  Next.js layout where components call Supabase directly. For a solo 2-month MVP this
  is a real cost: more files and ceremony per feature.
- We accept that cost because the rules are the product and will be exercised by
  tests repeatedly; the alternative (logic spread across React components and SQL)
  would be cheaper to start but harder to keep correct as polls/selection/lifecycle
  interact.

## Alternatives considered

- **Layered (UI → Business → Data).** Simplest and fastest to start, ideal for thin
  CRUD with a 1–2 person team. Rejected as the *primary* model because business logic
  tends to settle into the data layer coupled to the DB, making the club invariants
  hard to isolate and test. (We still borrow its simplicity by not over-formalizing.)
- **Hexagonal (Ports & Adapters).** Effectively the same inward-dependency principle,
  framed around explicit input (driving) and output (driven) ports. We adopt its
  output-port idea (our repository interfaces *are* driven ports) but use Clean
  Architecture's framing and let `application` use cases play the input-port role
  rather than formalizing input ports separately.
