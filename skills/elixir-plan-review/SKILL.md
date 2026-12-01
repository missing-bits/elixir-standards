---
name: elixir-plan-review
description: Plan-review checklist for Elixir — toolchain versions, mix.lock, compile-time vs runtime config, process ownership, Ecto migrations and adapters, releases, ExUnit coverage, the Phoenix web layer; invoked by the plan-adversary agent.
---

# Elixir plan-review checklist

Walk every dimension against the reviewed plan; nothing passes by
default. Every finding cites a plan quote or file path as evidence.
Severities noted per dimension bind — do not re-grade them.

## 1. Toolchain versions

- The plan names the Elixir and OTP versions it targets, consistent
  with the project's version pins (`mise.toml` or `.tool-versions`) and
  the `elixir:` requirement in `mix.exs`. Unstated or conflicting
  versions → Important.

## 2. Dependencies and mix.lock

- A dependency change without `mix deps.get` and `mix.lock` committed
  in the same task → Important.
- A dev or test tool added without `only:` (and `runtime: false` where
  it never runs in the app) → Minor.

## 3. Compile-time vs runtime config

- A value a release must set at deploy time (URL, secret, path, port)
  read from `config/*.exs` or `Application.compile_env` instead of
  `config/runtime.exs` → Important; a secret committed to any config
  file → Critical.

## 4. Processes and supervision

- A new process without a named supervisor and restart strategy, or
  work started with a bare `spawn`/`Task.start` → Important.
- A process introduced only to organize code, with no state,
  concurrency or fault-isolation need → Important.
- Blocking work (I/O, slow calls) planned inside `init/1` or behind a
  single GenServer on a request path → Important.

## 5. Ecto migrations and adapters

- A migration that cannot roll back (no `down/0` for an irreversible
  `change/0`), or an edit to an already-applied migration → Important.
- Data migration mixed into a schema migration → Important.
- When the project supports two adapters, SQL or migration operations
  one adapter does not support, or no task running the test suite
  against both → Important.
- Money stored as `:float`, or as `:decimal` on a Repo that can run on
  SQLite → Critical.
- A new table with an integer primary key where the project uses UUID
  keys → Minor.

## 6. Releases

- A release step that builds on a different OS or architecture than
  the target while the project has NIF dependencies → Critical.
- Runtime configuration or secrets the release needs, not listed in
  the plan with their source (environment variable, file) → Important.

## 7. ExUnit coverage

- New behaviour without a named test (file plus test name) →
  Important.
- A planned test that never exercises the changed code path →
  Important.
- Coverage follows the coverage-of-change stance (elixir-testing): the
  review judges the CHANGE's tests; a numeric repo-wide threshold
  applies only when the project records one. A planned CI step running
  `mix test --cover` without `test_coverage: [summary: [threshold: N]]`
  in `mix.exs` → Minor: Mix then enforces its default 90% gate.

## 8. Phoenix web layer

Applies when the plan touches the router, controllers, templates or
plugs (elixir-phoenix).

- A new or changed endpoint without a ConnCase test (file plus test
  name) → Important.
- A state-changing action called through htmx without a plan for the
  CSRF token and the success response (`HX-Redirect` or a fragment) →
  Important.
- A controller or template reaching `Repo`, `Ecto.Query` or another
  context's schemas → Important.
- A new route without its pipeline and authentication named →
  Important.
