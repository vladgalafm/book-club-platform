# CLAUDE.md — Book Clubs Platform

Project-level instructions. These complement (do not replace) the global
`~/.claude/CLAUDE.md`. Where they overlap, project rules win.

## Project

Book Clubs Platform — a PWA web app for online book clubs to maintain a shared
library, vote for future reads, run selection polls, track reading status, and
publish announcements. Solo-dev MVP, ~2 months part-time, Ukraine-focused.

Key docs:
- [`SPEC.md`](./SPEC.md) — **single source of truth**: goals, non-goals, features,
  technical decisions, acceptance criteria.
- [`ARCHITECTURE.md`](./ARCHITECTURE.md) — Clean Architecture as applied to this project.
- [`docs/adr/`](./docs/adr/) — Architecture Decision Records.

## Dependency Rule (the core constraint)

Dependencies point **inward only**. Inner layers know nothing about outer ones.

```
presentation ─→ application ─→ domain
infrastructure ─→ application ─→ domain
                  (and infrastructure ─→ domain to implement ports)
```

- **`domain`** depends on **nothing**. No imports of frameworks, Supabase, HTTP,
  React, or Node APIs. Pure TypeScript: entities, value objects, domain errors,
  and repository interfaces (ports).
- **`application`** depends only on `domain`. No framework/Supabase/HTTP imports.
  Orchestrates domain objects through ports; never touches concrete adapters.
- **`infrastructure`** depends on `application` and `domain`. This is the **only**
  layer allowed to import Supabase. It implements the ports declared in `domain`.
  Supabase-generated DB types live here and nowhere else.
- **`presentation`** depends on `application` (and `domain` types). Framework-facing
  (Next.js, React, shadcn/ui). Holds no business rules.

If you find yourself importing `@supabase/*` outside `infrastructure`, or importing
`react`/`next` inside `domain` or `application`, the dependency rule is being
violated — stop and rethink the placement.

## Layer responsibilities

| Layer            | Contains                                                        | May import            |
| ---------------- | --------------------------------------------------------------- | --------------------- |
| `domain`         | Entities, value objects, domain errors, repository ports        | nothing               |
| `application`    | Use cases / services that orchestrate domain via ports          | `domain`              |
| `infrastructure` | Supabase repository implementations, client factory, DB types   | `application`, `domain` |
| `presentation`   | React components, controllers/view-models, Next.js entry points | `application`, `domain` |

## Conventions

- **Feature-first layout** inside every layer. Core features:
  `auth`, `clubs`, `library`, `polls`, `reading`, `announcements`, plus a
  `shared/` folder per layer for cross-feature primitives.
- **File naming** (Clean Architecture reference layout):
  - Entities / value objects: PascalCase — `Club.ts`, `LibraryBook.ts`.
  - Repository ports: `I`-prefixed interface — `IClubRepository.ts` (declared in
    `domain`, implemented in `infrastructure` as e.g. `SupabaseClubRepository.ts`).
  - Domain errors: `errors.ts` per feature.
- **Ports in `domain`, adapters in `infrastructure`.** The domain declares what it
  needs; infrastructure provides it.
- **Ukrainian-only UI strings.** All user-facing copy is Ukrainian. Code,
  identifiers, comments, and docs stay in English.

## Commands

Run via the `Makefile` (these wrap npm scripts / Supabase CLI that exist after the
Next.js + Supabase bootstrap step):

- `make install`   — install dependencies (`npm install`)
- `make dev`       — run the dev server (`npm run dev`)
- `make build`     — production build (`npm run build`)
- `make lint`      — lint
- `make typecheck` — TypeScript type check
- `make test`      — run tests
- `make migrate`   — apply Supabase migrations
- `make help`      — list available targets (default)
