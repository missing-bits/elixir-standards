# Elixir plan-review checklist — web layer

Part of the `elixir-plan-review` checklist. The same rules bind: every
finding cites a plan quote or file path, and the severities are fixed.

## 8. Phoenix web layer

Applies when the plan touches the router, controllers, templates or
plugs (elixir-phoenix).

- A new or changed endpoint without a ConnCase test (file plus test
  name) → Important.
- A state-changing action called through htmx without a plan for the
  CSRF token and the success response (`HX-Redirect` or a fragment) →
  Important.
- A controller or template reaching `Repo`, `Ecto.Query` or another
  context's schemas → Important.
- A new route without its pipeline and authentication named →
  Important.

## 9. Phoenix LiveView

Applies when the plan touches a LiveView (elixir-phoenix-liveview).

- A protected LiveView guarded only by a plug or pipeline, with no
  `on_mount` hook on its `live_session` → Critical.
- A state-changing event whose permission is described only as a
  hidden or disabled button, with no server-side check → Critical.
- A record, session or notification created "when the page opens"
  without saying it happens only on the connected mount → Critical.
- Logout, role removal or account blocking changed without
  disconnecting live sockets → Critical.
- Multi-step or long-lived state (wizard, import, timed session,
  uploaded content) with no statement of where it lives across a
  reconnect or deploy; a time limit planned as a countdown instead of
  a stored deadline → Important.
- A route taking an id or filter from the URL without saying what a
  malformed or unknown value does → Important.
- A large or live-updated list planned as a plain assign, or a slow
  query or external call planned inline in `mount` → Important.
- No LiveViewTest for the unauthorized mount or the unauthorized
  event → Important.
