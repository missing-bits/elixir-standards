---
name: elixir-ecto
description: Use when writing or reviewing Ecto code — schemas, changesets, migrations, Repo calls, transactions and Ecto.Multi, the SQL sandbox and DataCase, and one Repo that must run on both SQLite and Postgres.
---

# Ecto

Cite rules in review findings as `(standard: elixir-ecto, rule: <id>)`.
Rules assume ecto/ecto_sql 3.13 or later. Repo calls live inside
contexts (elixir-phoenix, `phx-context-boundary`); config belongs to
elixir-project-layout, general ExUnit to elixir-testing.

## Schemas

- Money is an `:integer` of minor units (`total_cents`), never `:float`.
  `:decimal` only when the Repo never runs on SQLite: ecto_sqlite3 stores
  it with numeric affinity, so three `0.1` rows sum to
  `0.30000000000000004`.
(id: `ecto-money`; severity: critical; kind: defect; source: `Ecto.Schema` — "Primitive types"; integer-cents rule is this standard)
- Primary keys are UUIDs: `@primary_key {:id, :binary_id, autogenerate: true}`
  and `@foreign_key_type :binary_id`, from a shared base schema or
  `--binary-id`. For time-ordered UUIDv7 (ecto 3.14+) the type must be
  `Ecto.UUID`: `{:id, Ecto.UUID, autogenerate: [version: 7]}`. Each
  migration states it per table (`primary_key: false`, `:binary_id` id,
  `references(..., type: :binary_id)`), giving `uuid` on Postgres and
  `TEXT` on SQLite. An existing integer-id table is not a finding.
  Examples: [reference/schema.ex](reference/schema.ex).
(id: `ecto-uuid-keys`; severity: minor; source: this standard; `Ecto.Schema` — "Schema attributes", `Ecto.UUID`)
- An id from a URL or payload goes through `Ecto.UUID.cast/1` before a
  query. A malformed id makes `Repo.get/2` raise `Ecto.Query.CastError`
  on Postgres and quietly return `nil` on SQLite.
(id: `ecto-uuid-cast`; severity: important; source: `Ecto.UUID` — "cast/1"; `Ecto.Repo` — "c:get/3")
- `timestamps(type: :utc_datetime)` (or `_usec`), via `@timestamps_opts`.
  The default `:naive_datetime` has no zone, which breaks once rows move
  between apps.
(id: `ecto-timestamps-utc`; severity: important; source: `Ecto.Schema` — "timestamps/1")

## Changesets

- One changeset per use case, each with its own `cast/3` allow-list.
  Server-owned fields (role, owner id, computed totals) never enter a
  list that receives user params; set them with `put_change/3` or
  `put_assoc/3`.
(id: `ecto-cast-allow-list`; severity: important; source: `Ecto.Changeset` — "cast/4")

Sub-rules:
- a role, owner or price field cast from request params (id:
  `ecto-cast-allow-list.mass-assignment`; severity: critical; kind: defect)

- Validations give feedback; database constraints are the guarantee.
  Each unique index, check and foreign key a changeset can hit has its
  `*_constraint/3`, or `Repo.insert/2` raises `Ecto.ConstraintError`
  instead of returning `{:error, changeset}`. `unsafe_validate_unique/4`
  never replaces the index.
(id: `ecto-constraints`; severity: important; source: `Ecto.Changeset` — "Validations and constraints")

## Migrations

- `change/0` holds only reversible commands (`modify` with `from:`,
  `remove` with the type, `execute/2` with both strings); anything else
  goes in `up/0`/`down/0`. Rolling back an irreversible `change` raises.
(id: `ecto-migration-reversible`; severity: important; source: `Ecto.Migration` — "Change")
- Never edit a migration that has run outside your machine:
  `schema_migrations` stores only the version, so the edit silently never
  runs there. Write a new one.
(id: `ecto-migration-immutable`; severity: important; source: `Ecto.Migration`)
- Data changes go in their own migration, in SQL via `execute/2`, never
  calling application schemas or contexts, which change later. Every
  `references/2` column gets `create index`; no adapter adds one.
  Example: [reference/migration.exs](reference/migration.exs).
(id: `ecto-migration-content`; severity: important; source: `Ecto.Migration` — "references/2"; data-migration split is this standard)

## Transactions

- Writes that succeed or fail together run in one `Repo.transact/2`
  (`transaction/2` is soft-deprecated), chained with `with` so the first
  `{:error, _}` aborts; `Ecto.Multi` when steps are composed across
  functions. No HTTP calls or messages to other processes inside.
(id: `ecto-transact`; severity: important; source: `Ecto.Repo` — "c:transact/2"; `Ecto.Multi`)

Sub-rules:
- related writes in separate Repo calls with no transaction (id:
  `ecto-transact.partial-write`; severity: critical; kind: defect)

## Sandbox and DataCase

- `test_helper.exs` sets `Sandbox.mode(Repo, :manual)`; `DataCase` calls
  `Sandbox.start_owner!(Repo, shared: not tags[:async])` and stops it in
  `on_exit`. Processes a test starts get `Sandbox.allow/3`.
- On SQLite, DB tests are never `async: true`: one writer at a time, so a
  concurrent test fails with `Database busy` after `:busy_timeout`.
(id: `ecto-sandbox`; severity: important; source: `Ecto.Adapters.SQL.Sandbox`; `Ecto.Adapters.SQLite3` — "Async Sandbox testing")

## One Repo on SQLite and Postgres

- The Repo takes `adapter: Application.compile_env(:app, [__MODULE__, :adapter], default)`.
  Each adapter builds into its own `MIX_BUILD_PATH` (or `--force`): a
  stale build refuses to boot with a compile-time/runtime mismatch. CI
  runs migrations and the suite once per adapter.
(id: `ecto-adapter-compile-time`; severity: important; source: Elixir `Application` — "compile_env/3")
- Shared code and migrations use only what both support: no `modify`
  (SQLite raises `ALTER COLUMN not supported`; add, copy, drop instead);
  no `ilike/2`; `like/2` is case-insensitive on SQLite only, so store
  normalised values and compare with `==`; `foreign_key_constraint/3`
  does not convert on SQLite (the insert raises), so check the parent
  exists when the user must see the error.
(id: `ecto-portable`; severity: important; source: `Ecto.Adapters.SQLite3` — "Limitations and caveats")
