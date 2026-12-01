# elixir-standards

Elixir coding standards for the Mix + ExUnit + Ecto + Phoenix toolchain:
Mix builds, tests and releases; `mix format` formats; Credo lints;
ExUnit tests; Ecto talks to the database; Phoenix serves the web layer.
Every rule names its source: an official documentation page, or "this
standard" for a house decision.

## Standards skills

| Skill | Scope |
|---|---|
| `elixir-code-style` | naming, pattern matching, pipes, `with`, error tuples, docs, typespecs, `mix format`, Credo |
| `elixir-project-layout` | Mix project structure, dependencies, compile-time vs runtime config, releases |
| `elixir-otp` | when to use a process, supervision, GenServer, Task, Registry |
| `elixir-testing` | ExUnit structure, async tests, setup, tags, Mox, coverage of the change |
| `elixir-ecto` | schemas, changesets, migrations, transactions, the SQL sandbox, adapter portability |
| `elixir-phoenix` | router and pipelines, controllers, htmx requests, HEEx, components and forms, contexts, ConnCase tests |
| `elixir-phoenix-liveview` | LiveView lifecycle, authorization, live navigation, forms, state across reconnects, LiveViewTest; for projects that use `phoenix_live_view` |

## Review stack

- **`elixir-code-review` skill** — audits Elixir code against the
  standards skills and writes one review report per run to
  `docs/code-review/`. A caller that writes no files can use it as a
  rule list and checklist only.
- **`elixir-code-reviewer` agent** — reviews a diff or named files and
  returns findings by severity.
- **`/elixir-review` command** — reviews the current diff or named
  files in the background.

## working-process integration

- **`elixir-plan-review` skill** — the checklist the working-process
  plan-adversary agent loads when a plan touches Elixir.
- **`rules/elixir-toolchain.md`** — a Rules payload. This plugin is not
  in the Missing Bits marketplace yet, so `sync-rules` does not
  discover it; install the rule by naming this plugin's `rules/`
  directory to `sync-rules`.
- When the working-process review-reports rule is installed, its report
  contract governs; otherwise the review skill's inline fallback applies.

The plugin has no dependency on working-process; every mention of it is
conditional.

## Install

Straight from this repository, through its development marketplace:

```
/plugin marketplace add missing-bits/elixir-standards
/plugin install elixir-standards@elixir-standards-dev
```

## Versioning

Semver in `.claude-plugin/plugin.json`. Changes land under
`## Unreleased` in `CHANGELOG.md`; a release renames that heading to
`## <version> — <date>` and bumps the version. Installed copies update
only when the version changes.

## License

MIT
