---
name: elixir-testing
description: Use when writing or reviewing ExUnit tests — test file layout and naming, describe blocks, async, setup and context, tags for slow or integration tests, Mox at external boundaries, testing processes, running doctests, and coverage of the change.
---

# Elixir testing

Cite rules in review findings as `(standard: elixir-testing, rule: <id>)`.
The Ecto SQL sandbox and `DataCase` belong to elixir-ecto, `ConnCase`
to elixir-phoenix, doc examples to elixir-code-style, process design to
elixir-otp. Examples: [reference/poller_test.exs](reference/poller_test.exs),
[reference/test_helper.exs](reference/test_helper.exs).

## Suite structure

- `test/` mirrors `lib/`: `lib/my_app/poller.ex` is tested in
  `test/my_app/poller_test.exs`, module `MyApp.PollerTest`. (id:
  `test-mirror`; severity: minor; source: `mix test` — "test/**/*_test.exs"; the mirror rule is this standard)
- Every test file ends in `_test.exs`. A file named otherwise, such as
  `poller_tests.exs`, gets a warning and its tests never run. (id:
  `test-file-suffix`; severity: important; source: `mix test` — `:test_load_filters`, `:test_pattern`)
- One `describe "fun/arity"` per public function, or per behaviour
  for a process. Test names state the behaviour
  (`"returns an error for an unknown id"`), not the call. `describe`
  blocks do not nest. For shared preparation, use named setups
  (`setup [:start_poller, :subscribe]`). (id: `test-describe`;
  severity: minor; source: ExUnit.Case — "describe/2"; behaviour naming is this standard)

## Concurrency

`use ExUnit.Case, async: true` is the default for every module. The
generator omits it, and ExUnit defaults to `false`. A module is
`async: false` when its tests change global state: `Application.put_env`,
a process or ETS table registered under a fixed name, the working
directory, files at fixed paths, or Mox in global mode. Files go under
`@tag :tmp_dir`, which gives each test its own directory and keeps the
module async.
(id: `test-async`; severity: important; source: ExUnit.Case — "use ExUnit.Case" `:async` option, "Tmp Dir")

## Setup and context

- `setup` returns a map or keyword list that is merged into the
  context. Tests take what they need by pattern
  (`%{poller: poller}`), never from module attributes or the process
  dictionary. `on_exit/2` undoes what a setup changed outside the test.
- `setup_all` only for expensive, read-only resources: it runs once
  in a separate process, so its state is shared by every test.
(id: `test-setup`; severity: minor; source: ExUnit.Callbacks — "Context", "on_exit/2")

## Test data

Test data comes from plain functions in `test/support` (a `Factory`
module with `insert/2`) that build valid records with unique values and
take overrides for what the test cares about. Add a factory library
only when plain functions stop being enough.
(id: `test-factories`; severity: minor; source: this standard)

## Testing processes

- Start a process under test with `start_supervised!/2`. It is
  guaranteed to stop before the next test starts. Bare `start_link` or
  `spawn` gives no such guarantee, so a named process can still be
  alive when the next test runs. (id: `test-start-supervised`; severity: important; source: ExUnit.Callbacks — "start_supervised/2")
- Wait for asynchronous work with `assert_receive` (default timeout
  100 ms) or `refute_receive`, never `Process.sleep`. Sleeping is
  either too short (flaky) or too long (slow). Make the process send a
  message or answer a call the test can wait on. (id: `test-no-sleep`; severity: important; source: ExUnit.Assertions — "assert_receive/3")

## Tags

Tests that need real hardware, a network or a long run carry a tag
(`@tag :integration`, `@describetag`, `@moduletag`).
`test/test_helper.exs` excludes it with `ExUnit.configure(exclude:
[:integration])`, so a plain `mix test` stays fast and hermetic; run
them with `mix test --include integration` or `--only integration`.
(id: `test-tags`; severity: minor; source: ExUnit.Case — "Tags", "Filters"; `mix test` — "--include", "--only")

## Mox at boundaries

- Mock only a behaviour you define at a boundary you do not own: a
  device, an HTTP API, a clock. The code under test picks the
  implementation from application config. Never mock your own contexts
  or modules. Test them for real.
- No ad-hoc mocks: `Mox.defmock(MyApp.DeviceMock, for: MyApp.Device)`
  runs once in `test_helper.exs`, or in `test/support/mocks.ex` when it
  must exist at compile time.
- Every module that uses `expect` runs `setup :verify_on_exit!`.
- Processes the test starts (`start_supervised!`, `Task`) see its
  expectations without help. A process the test did not start needs
  `allow/3`, or global mode with `async: false`.
(id: `test-mox-boundaries`; severity: important; source: Mox — module docs; "Mocks and explicit contracts" (Dashbit blog), linked from them)

## Doctests

A module whose docs carry `iex>` examples has `doctest MyModule` in its
own test file, so the examples fail when they go stale. Examples with
side effects are not doctests, because doctests capture no output and
run in no sandbox. (id: `test-doctest`; severity: minor; source: ExUnit.DocTest — "When not to use doctest")

## Coverage

Coverage is measured with `mix test --cover`. New and changed code
ships with tests that cover its behaviour, and reviewers judge
coverage of the change, not the historical total. `mix test --cover`
exits non-zero below its default 90% threshold, so a project that runs
it in CI records its gate in `mix.exs` as
`test_coverage: [summary: [threshold: N]]` (`0` = no gate).
(id: `test-coverage-of-change`; severity: important; source: `mix test` — "Coverage"; coverage of the change is this standard)
