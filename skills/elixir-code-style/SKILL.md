---
name: elixir-code-style
description: Use when writing or reviewing Elixir code at the module and function level — naming, pattern matching and multi-clause functions, pipes, `with`, error tuples versus raising, @moduledoc/@doc and typespecs, compiler type warnings, and the `mix format` and Credo setup.
---

# Elixir code style

Cite rules in review findings as `(standard: elixir-code-style, rule: <id>)`.
Running doctests belongs to elixir-testing, adding dependencies to
elixir-project-layout. Before/after pairs for the idiom rules are in
[reference/idioms.md](reference/idioms.md).

## Toolchain

Formatter, Credo, compiler warnings and suppressions. Read it before touching tool config or CI. Rules `style-format`, `style-credo`, `style-compiler-warnings`, `style-suppressions`:
[reference/toolchain.md](reference/toolchain.md).

## Naming

- Modules are `CamelCase`; functions, variables and files `snake_case`,
  a file named after the module it defines.
- A function returning a boolean ends in `?`. The `is_` prefix is only
  for checks allowed in guards, and never combines with `?`.
- `name!` raises on failure; `name` returns a tuple for the same
  failure. `size` in a name means constant time, `length` linear.
(id: `style-naming`; severity: minor; source: Elixir docs — "Naming conventions")

Sub-rules:
- a `!` function that does not raise, or a non-`!` function that
  raises for an expected failure (id: `style-naming.misleading-bang`;
  severity: important)

## Idioms

- **Match, don't test.** Branch on data shape with function heads,
  `case` and guards instead of `if`/`cond` chains over fields. Match
  only the shapes you expect, so bad input crashes at the match
  instead of flowing on as `nil`. Use `map.key` for required keys and
  `map[:key]` only for optional ones.
(id: `style-assertive-match`; severity: important; source: Elixir docs — "Code-related anti-patterns": non-assertive pattern matching, non-assertive map access)
- A regex that validates a whole value is anchored with `\A` and `\z`.
  `$` also matches before a final line break: `~r/^a@b$/` accepts
  `"a@b\n"`, and the line break is stored with the value.
(id: `style-regex-anchors`; severity: important; source: `Regex` — "Modifiers"; checked on Elixir 1.20)
- **Pipes for transformations.** Start a pipe with a value, not a
  call, and use it for two or more steps. Write parentheses on every
  piped call. Pipe into an anonymous function with `then/2`, not
  `fun.()` mid-pipe.
(id: `style-pipes`; severity: minor; source: Elixir docs — `Kernel.|>/2`; the value start and two-step threshold are this standard)
- **`with` for a chain of fallible steps.** Each `<-` returns
  `{:ok, _}` or an already-normalized `{:error, _}`, so `with` needs no
  `else` or a short one. An `else` that does not match every failure
  raises `WithClauseError`. Normalize errors in small private helpers.
(id: `style-with`; severity: important; source: Elixir docs — `Kernel.SpecialForms.with/1`; "Code-related anti-patterns": complex `else` clauses in `with`)

## Errors

- An expected failure (bad input, not found, invalid state) returns
  `{:ok, value}` or `{:error, reason}`, and the caller branches with
  `case` or `with`. `try/rescue` is not control flow.
- Offer a `name!` variant only when callers need it, built on top of
  `name`. Raise for programmer errors and broken invariants.
(id: `style-error-tuples`; severity: important; source: Elixir docs — "Design-related anti-patterns": exceptions for control-flow)

## Atoms

- Never turn external input (params, headers, file contents) into atoms
  with `String.to_atom/1` or `List.to_atom/1`. Atoms are never garbage
  collected, and filling the atom table crashes the whole VM. Map known
  strings to atoms explicitly, or use `String.to_existing_atom/1`.
(id: `style-dynamic-atoms`; severity: critical; kind: defect; source: Elixir docs — "Code-related anti-patterns": dynamic atom creation)

## Documentation and typespecs

- Every public module has a `@moduledoc`; internal modules say
  `@moduledoc false`. Public functions have a `@doc`, and examples are
  written as `iex>` doctests so they are checked. Comments explain the
  why for readers of the source; docs are the caller's contract.
  Framework plumbing is exempt, as in Credo's `ModuleDoc` default:
  modules named `*Controller`, `*HTML`, `*JSON`, `*Live`, `*Socket`,
  `Endpoint`, `Router`, `Repo`, `Telemetry`, `Layouts`, `Mailer`, the
  generated `*Web` module, and `.exs` files.
(id: `style-docs`; severity: minor; source: Elixir docs — "Writing documentation"; `Credo.Check.Readability.ModuleDoc` defaults)
- Public functions of every module outside the web layer carry `@spec`;
  shared data shapes get `@type` with `@typedoc`. Callbacks marked
  `@impl` and controller actions need none. The compiler never reads
  typespecs, so a wrong `@spec` goes unreported. Only Dialyzer checks
  them; dialyxir is opt-in per project.
(id: `style-typespecs`; severity: minor; source: Elixir docs — "Typespecs reference")
