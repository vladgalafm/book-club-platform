# ARCHITECTURE.md — Book Clubs Platform

This project uses **Clean Architecture** ("цибулева" / onion). The whole point is
that business rules sit at the center, isolated from delivery and infrastructure
details, and **dependencies point inward only**. The domain knows nothing about
Supabase, HTTP, React, or Next.js — so the invariants that matter (one Current
Selection per club, deterministic poll resolution, deletion restrictions) can be
unit-tested without a database or a browser.

## The rings

```
            ┌─────────────────────────────────────────────┐
            │                presentation                  │  Next.js (future src/app/),
            │   React components, controllers/view-models   │  shadcn/ui — Ukrainian UI
            │   ┌─────────────────────────────────────┐    │
            │   │            application              │    │  use cases / services:
            │   │   orchestrates domain via ports     │    │  CreatePoll, ResolvePoll,
            │   │   ┌─────────────────────────────┐   │    │  SelectCurrentBook, ...
            │   │   │          domain             │   │    │
            │   │   │  entities, value objects,   │   │    │  Club, LibraryBook, Poll,
            │   │   │  domain errors, PORTS (I…)  │   │    │  IClubRepository (interface)
            │   │   └─────────────────────────────┘   │    │
            │   └─────────────────────────────────────┘    │
            └─────────────────────────────────────────────┘

        infrastructure  ─── implements the domain PORTS ───┐
        SupabaseClubRepository, Supabase client + DB types  │
        (the ONLY layer that imports @supabase/*)           │
                                                            ▼
   Dependency arrows (inward only):
     presentation ──→ application ──→ domain
     infrastructure ─→ application ──→ domain   (and infrastructure ─→ domain to implement ports)
     domain ──→ (nothing)
```

The **Dependency Inversion** trick that makes this work: `domain` declares an
*interface* (a port, e.g. `IClubRepository`) describing what it needs; `application`
depends on that interface; `infrastructure` provides a concrete *implementation*
(`SupabaseClubRepository`) that gets injected at the composition root. The arrow of
*source-code dependency* points inward even though the arrow of *control flow* (a DB
call) points outward. That inversion is what keeps the center pure.

## Where the external pieces sit

- **Supabase** is an **infrastructure adapter**. Auth, Postgres, RLS, Storage, and
  the generated DB types all live behind `src/infrastructure/` (with cross-cutting
  client setup in `src/infrastructure/supabase/`). Repository implementations there
  satisfy the ports declared in `src/domain/`. No other layer imports Supabase.
- **Next.js** is **presentation**. It's a delivery mechanism, not the application.
  - **Deferred `src/app/` decision:** this scaffold step does **not** create an
    `app/` folder. With no Next.js installed it would be a misleading empty stub.
    The intent is recorded here and in ADR-0001: at Next.js bootstrap, the App
    Router becomes **`src/app/`**, acting as the thin entry into the presentation
    layer (server components/route handlers call `application` use cases). The move
    is trivially reversible (`git mv`). Documenting it now keeps the decision from
    being lost without polluting the tree with a speculative empty directory.

## Feature-first layering

Each layer is split **by feature**, not by technical type, so all the pieces of one
capability live close together:

```
src/<layer>/{shared, auth, clubs, library, polls, reading, announcements}/
```

`shared/` per layer holds cross-feature primitives (base `Entity`/`ValueObject`/
`Result` in `domain`, shared services in `application`, UI primitives/layout in
`presentation`). A future `notifications` feature slots in as one more folder per
layer — the spec keeps the architecture ready for it without creating it now.

## Why Clean, briefly (vs the alternatives)

- **Layered (UI → Business → Data):** simplest, fastest to start — but business
  logic tends to leak into the data layer and couples to the DB, which makes the
  club invariants hard to test in isolation. Good for thin CRUD; weak when the rules
  *are* the product.
- **Hexagonal (Ports & Adapters):** essentially the same inward-dependency idea,
  framed around explicit input (driving) and output (driven) ports. Clean
  Architecture is the variant chosen here; our repository interfaces are exactly
  Hexagonal's output ports. We don't formalize input ports separately — the
  `application` use cases serve that role.

Full rationale and trade-offs: [`docs/adr/0001-initial-setup.md`](./docs/adr/0001-initial-setup.md).
