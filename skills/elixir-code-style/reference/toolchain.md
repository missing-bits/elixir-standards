# Toolchain

"The gate" is the `precommit` alias (elixir-project-layout,
`layout-precommit`), run by developers and by CI where there is one.

Part of the `elixir-code-style` skill. Cite rules in review findings as
`(standard: elixir-code-style, rule: <id>)`.

- `mix format` is the only formatter. `.formatter.exs` is committed, and
  the gate runs `mix format --check-formatted`, which exits non-zero on any
  unformatted file. Without `.formatter.exs`, `mix format` with no
  arguments fails. Keep the `import_deps` and `plugins` the Phoenix
  generator writes: without `import_deps: [:ecto]`, the formatter
  rewrites `field :name, :string` to `field(:name, :string)`.
(id: `style-format`; severity: important; source: `mix format` task docs)
- Credo is a dev and test dependency, and the gate runs
  `mix credo --strict`. The default run hides
  low-priority issues (line length among them) and exits 0 when only
  those exist; `--strict` reports them and exits non-zero. Checks such
  as `UnsafeToAtom` and `Specs` are off by default. Commit a
  `.credo.exs` only to enable or tune a check; the `extra:` key adds
  checks on top of the defaults, as in
  [reference/credo.exs](credo.exs).
(id: `style-credo`; severity: minor; source: Credo docs — "Basic Usage")
- The gate compiles with `mix compile --warnings-as-errors`. The compiler's
  type checker runs on every build without annotations: it infers types
  and warns only where a call is certain to fail, such as
  `String.upcase(123)` or a struct update on a variable not matched as
  that struct. A type warning is a bug report, not noise.
(id: `style-compiler-warnings`; severity: important; source: Elixir docs — "Gradual set-theoretic types")
- Every suppression (a `credo:disable` comment, a Dialyzer ignore
  entry, a disabled check) carries a comment saying why and when it can
  go.
(id: `style-suppressions`; severity: minor; source: this standard)
