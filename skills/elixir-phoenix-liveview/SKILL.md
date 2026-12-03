---
name: elixir-phoenix-liveview
description: Use when building or reviewing Phoenix LiveView code — mount and the connected lifecycle, on_mount hooks and live_session, authorization in handle_event, URL params and live navigation, state that must survive a reconnect, forms, streams, async assigns, LiveComponents, and LiveViewTest tests.
---

# Phoenix LiveView

For projects that depend on `phoenix_live_view`. The rules of
elixir-phoenix still apply; process rules are in elixir-otp, ids and
changesets in elixir-ecto, ExUnit in elixir-testing. Cite rules as
`(standard: elixir-phoenix-liveview, rule: <id>)`. Examples:
[reference/project_live.ex](reference/project_live.ex),
[reference/project_live_test.exs](reference/project_live_test.exs).

## Mount runs twice

- `mount/3` runs for the HTTP render and again when the socket
  connects, each time from empty assigns. Work that belongs to the live
  process (PubSub subscriptions, timers, messages to `self()`) runs
  only under `connected?(socket)`.
(id: `lv-mount-twice`; severity: important; source: `Phoenix.LiveView` — "c:mount/3", "connected?/1")

Sub-rules:
- a write that is not idempotent (an insert, a counter, an email) in
  `mount/3` or an `on_mount` hook outside `connected?/1`: it runs twice
  per page load, and once for every crawler (id:
  `lv-mount-twice.duplicate-write`; severity: critical; kind: defect)

## Authentication and authorization

- Every `live` route sits in a `live_session` whose `on_mount` hook
  repeats the checks of the plug pipeline around it. Live navigation
  inside a `live_session` and every reconnect run `mount/3` without
  passing through the plugs.
- Every `handle_event/3` that touches protected data authorizes the
  caller on the server, by passing the user or scope from the socket
  assigns to the context. A client can send any event with any payload,
  whatever the page renders.
(id: `lv-authz`; severity: important; source: LiveView guides — "Security considerations")

Sub-rules:
- a LiveView guarded by plugs alone, with no check in `on_mount` or
  `mount/3` (id: `lv-authz.mount-unchecked`; severity: critical; kind:
  defect)
- an event guarded only by a hidden or disabled control, the LiveView
  form of `phx-router-pipelines.ui-only-authz` in elixir-phoenix (id:
  `lv-authz.event-unchecked`; severity: critical; kind: defect)
- logout or revoked access that leaves live sockets open: the session
  has no `live_socket_id`, or nothing broadcasts `"disconnect"` on it
  (id: `lv-authz.live-socket-id`; severity: critical; kind: hardening)

## Params and navigation

- Params in `mount/3` and `handle_params/3` and event payloads are
  user input: check them against an allow-list or cast them (ids as
  `ecto-uuid-cast` in elixir-ecto requires). A missing record or
  malformed id ends in a redirect or an exception with a 404 status.
  A raise from a failed parse is a 500 on the HTTP mount and a crashed
  process after it.
(id: `lv-params-validated`; severity: important; source: LiveView guides — "Security considerations" (Never trust user input), "Live navigation" (handle_params/3), "Error and exception handling")
- `patch` and `push_patch/2` target the current LiveView, `navigate`
  and `push_navigate/2` a LiveView in the same `live_session`; anything
  else uses `href` or `redirect/2`. The server refuses a live
  navigation across that boundary, logs a warning, and the client falls
  back to a full page load.
(id: `lv-navigation`; severity: minor; source: LiveView guides — "Live navigation")

## State that survives a remount

- Assigns die with the process: a crash, a dropped connection or a
  deploy remounts the LiveView from nothing. State the user must not
  lose lives where a remount finds it: in the URL (`patch` plus
  `handle_params/3`) for tabs, filters and pages, and in the database
  for the rest — a wizard's finished steps, an uploaded file's content,
  a deadline stored as a timestamp, never a countdown kept in assigns.
(id: `lv-state-survives-remount`; severity: important; source: LiveView guides — "Deployments and recovery", "Error and exception handling")
- Every form with `phx-change` has a stable `id`: only such forms get
  their input replayed to the server after a reconnect. A form whose
  server state is built step by step names a `phx-auto-recover` event.
(id: `lv-form-recovery`; severity: important; source: LiveView guides — "Form bindings" (Recovery following crashes or disconnects))

## Events

- No attribute is named `phx-value-value`. The payload's `"value"` key
  comes from the element's own `value` property when it has one, and a
  `<button>` without a `value` attribute has `""`.
  `Phoenix.LiveViewTest` sends the attribute instead, so the test
  passes while the browser fails. Use a descriptive key
  (`phx-value-status`) or `JS.push/3` with `value:`.
(id: `lv-value-key`; severity: important; source: LiveView guides — "Bindings" (Click Events))

## Collections and slow work

Streams, async assigns and LiveComponents. Rules `lv-streams`, `lv-async`, `lv-live-component`:
[reference/collections-and-async.md](reference/collections-and-async.md).

## Tests

LiveViewTest conventions. Read it before writing or reviewing a LiveView test. Rules `lv-tests`:
[reference/tests.md](reference/tests.md).
