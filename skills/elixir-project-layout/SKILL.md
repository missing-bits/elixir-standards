---
name: elixir-project-layout
description: Use when creating or restructuring a Mix project, or reviewing changes to its structure — lib/ layout and module paths, dependencies and mix.lock, Elixir/OTP version pins, config files and compile-time vs runtime configuration, and building releases, Windows releases included.
---

# Elixir project layout

Cite rules in review findings as
`(standard: elixir-project-layout, rule: <id>)`. Language idioms belong
to elixir-code-style, application start-up to elixir-otp, the Ecto
adapter choice to elixir-ecto, and contexts as the web/domain boundary
to elixir-phoenix.

## Structure and boundaries

- Each module lives under `lib/<app>/` in the snake_case file path of
  its name: `MyApp.Orders.Invoice` in `lib/my_app/orders/invoice.ex`.
  The compiler does not check it, so review does.
  (id: `layout-module-path`; severity: minor; source: Elixir docs — "Naming conventions")
- Dependencies between modules, and between Mix projects, point one way.
  A compile-time cycle
  (`mix xref graph --format cycles --label compile-connected`) is a
  boundary bug. Runtime cycles are not counted: `Phoenix.VerifiedRoutes`
  creates one in every Phoenix app.
  (id: `layout-dep-direction`; severity: important; source: `mix xref`; the one-way rule is this standard)

## Dependencies

- A dev or test tool (Credo, Dialyxir) is declared with
  `only: [:dev, :test], runtime: false`, so the release leaves it out.
  (id: `layout-dev-deps`; severity: minor; source: `mix deps` — ":only", ":runtime")

  Sub-rules:
  - `runtime: false` or `only:` on a library the code calls at run
    time. The release omits it, and the first call crashes in production
    (id: `layout-dev-deps.runtime-lib`; severity: critical; kind: defect)
- `mix.lock` is committed and changes in the same commit as the
  `mix.exs` change that caused it. The gate runs `mix deps.get --check-locked`
  and `mix deps.unlock --check-unused`; both fail on a lock that does
  not match `mix.exs`.
  (id: `layout-lockfile`; severity: important; source: `mix deps.get`, `mix deps.unlock`; committing the lock is this standard)

## Toolchain versions

When the project uses mise, `mise.toml` pins exact Elixir and Erlang
versions as a matching pair (`elixir = "1.20.5-otp-29"` with
`erlang = "29.1.1"`), each with a comment giving its reason. The
`elixir:` requirement in `mix.exs` accepts the pinned Elixir: Mix
refuses to run a project whose requirement excludes the running one.
The pinned OTP is also the ERTS a release ships. Other tools in
`mise.toml` are outside this rule.
(id: `layout-toolchain-pin`; severity: important; source: `Mix.Tasks.Release` — ":include_erts"; the mise pin is this standard)

## Quality gate

- `mix.exs` keeps the `precommit` alias the Phoenix generator emits:
  `compile --warnings-as-errors`, `deps.unlock --unused`, `format`,
  `test`, with `preferred_envs: [precommit: :test]` in `cli/0`, plus
  `credo --strict`. The checking forms (`deps.unlock --check-unused`,
  `format --check-formatted`) are fine too. This alias is "the gate"
  other rules name; CI runs it when the project has CI, and a project
  without CI is not a finding. A missing Credo is one finding, under
  `style-credo`, not a second one here.
  (id: `layout-precommit`; severity: minor; source: Phoenix changelog 1.8.0 — "[phx.new] Add `mix precommit` alias"; `Mix.Project` — "CLI configuration")

## Configuration

Build-time vs runtime config files, secrets, `compile_env`. Rules
`layout-config-split`, `layout-runtime-secrets`,
`layout-runtime-required-env`, `layout-runtime-bind-address`,
`layout-compile-env` and their sub-rules:
[reference/configuration.md](reference/configuration.md).

## Releases

Applies when the project ships a `mix release`, Windows included. Rules
`layout-release-target`, `layout-release-windows`, `layout-release-eval`:
[reference/releases.md](reference/releases.md).
