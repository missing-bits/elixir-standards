# Mox at boundaries

Part of the `elixir-testing` skill. Cite rules in review findings as
`(standard: elixir-testing, rule: <id>)`.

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
