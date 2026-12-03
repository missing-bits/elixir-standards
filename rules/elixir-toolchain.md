---
paths:
  - "**/*.ex"
  - "**/*.exs"
  - "**/*.heex"
---

# Elixir toolchain

This project follows the elixir-standards toolchain:

- **Mix** builds, tests and releases. `mix.lock` is committed and
  changes in the same commit as `mix.exs`.
- **`mix format`** is the formatter; `.formatter.exs` is committed and
  the gate runs `mix format --check-formatted`.
- **Credo** lints: `mix credo`.
- **ExUnit** runs the tests: `mix test`.
- **`mix precommit`**, when the project defines the alias, is the gate
  to run before a commit.
- Public functions carry `@spec`; Dialyzer runs only where the project
  adds dialyxir.

When the elixir-standards plugin's skills are available, load the
matching one before working: `elixir-code-style` (idioms, typespecs,
formatter, Credo), `elixir-project-layout` (Mix structure, deps,
config, releases), `elixir-otp` (processes, supervision),
`elixir-testing` (ExUnit), `elixir-ecto` (schemas, changesets,
migrations, Repo), `elixir-phoenix` (web layer),
`elixir-phoenix-liveview` (LiveView). When they are not
available, the toolchain facts above still bind.
