# Tests

Part of the `elixir-phoenix-liveview` skill. Cite rules in review findings as
`(standard: elixir-phoenix-liveview, rule: <id>)`.

- Every LiveView has `Phoenix.LiveViewTest` tests in a `ConnCase`
  module. One in a guarded `live_session` has a test that mounts
  without the required session or role and asserts
  `{:error, {:redirect, _}}`.
- Tests drive what the page renders:
  `view |> element("#id") |> render_click()`, or `form/3` with
  `render_change/2` and `render_submit/2`.
  `render_click(view, "event", payload)` skips the lookup and passes
  for a control the page never renders, so keep it for authorization
  tests, which play a client sending an event it was not offered.
(id: `lv-tests`; severity: important; source: `Phoenix.LiveViewTest` — "Testing Events"; the element-first rule is this standard)
