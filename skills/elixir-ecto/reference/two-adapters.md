# One Repo on SQLite and Postgres

Part of the `elixir-ecto` skill. Cite rules in review findings as
`(standard: elixir-ecto, rule: <id>)`.

- The Repo takes `adapter: Application.compile_env(:app, [__MODULE__, :adapter], default)`.
  Each adapter builds into its own `MIX_BUILD_PATH` (or `--force`): a
  stale build refuses to boot with a compile-time/runtime mismatch.
  Migrations and the suite run once per adapter before a merge.
(id: `ecto-adapter-compile-time`; severity: important; source: Elixir `Application` — "compile_env/3")
- Shared code and migrations use only what both support: no `modify`
  (SQLite raises `ALTER COLUMN not supported`; add, copy, drop instead);
  no `ilike/2`; `like/2` is case-insensitive on SQLite only, so store
  normalised values and compare with `==`; `foreign_key_constraint/3`
  does not convert on SQLite (the insert raises), so check the parent
  exists when the user must see the error.
(id: `ecto-portable`; severity: important; source: `Ecto.Adapters.SQLite3` — "Limitations and caveats")
