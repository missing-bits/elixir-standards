---
name: elixir-phoenix
description: Use when building or reviewing the web layer of a Phoenix application — router and pipelines, controllers, HEEx templates and function components, htmx-driven partial rendering, contexts as the web/domain boundary, and ConnCase tests.
---

# Phoenix web layer

Scoped to server-rendered Phoenix (controllers and HEEx, optionally
driven by htmx). LiveView is out of scope. The `phoenix_live_view`
dependency stays, because `Phoenix.Component` and HEEx live in it.
Cite rules in review findings as
`(standard: elixir-phoenix, rule: <id>)`. Data access inside a context
belongs to elixir-ecto, general ExUnit to elixir-testing, and
configuration to elixir-project-layout.

## Contexts are the boundary

- The web layer (`*Web` modules) calls only the public functions of a
  context. It never calls `Repo`, builds an `Ecto.Query`, or reaches
  into another context's schemas to change them.
- A context never references `Plug.Conn`, `*Web` modules, or
  params-shaped maps beyond its changeset input. It returns
  `{:ok, value}` / `{:error, changeset | atom}`, and the controller
  decides what HTTP means.
(id: `phx-context-boundary`; severity: important; source: Phoenix guides — "Contexts")

## Router and pipelines

- Every browser route sits in a pipeline that runs
  `:protect_from_forgery` and `:put_secure_browser_headers`, as the
  generator emits. Authentication and authorization are plugs in a
  pipeline or a scope. Per-action checks scattered through controllers
  are not allowed.
- Paths are built with verified routes (`~p"/orders/#{order}"`), never
  string concatenation.
(id: `phx-router-pipelines`; severity: important; source: Phoenix guides — "Routing", "Plug"; `Phoenix.VerifiedRoutes`)

Sub-rules:
- a state-changing browser route outside CSRF protection (id:
  `phx-router-pipelines.csrf`; severity: critical; kind: defect)
- an action guarded only in the UI (a hidden link or button) that the
  server still accepts from an unauthorized caller (id:
  `phx-router-pipelines.ui-only-authz`; severity: critical; kind:
  defect)
- a hand-built path string where `~p` applies (id:
  `phx-router-pipelines.verified-routes`; severity: minor)

## Controllers

- An action does three things: it parses params, calls one context
  function, and renders or redirects. It contains no business rules and
  no queries.
- Branch on the context's result tuple in the action. Use
  `action_fallback` only when several actions share the same error
  translation.
(id: `phx-thin-controllers`; severity: important; source: Phoenix guides — "Controllers", "Contexts")

## htmx requests

These rules assume htmx 2.x; `responseHandling` does not exist in 1.x.

- One action serves both the full page and the htmx fragment. It checks
  the `hx-request` header and renders the fragment template or the full
  page. Do not add parallel "partial" routes.
- Every non-GET htmx request carries the CSRF token. Forms rendered
  with `<.form>` already include the hidden `_csrf_token` input, which
  htmx prefers. For requests outside a form, put
  `hx-headers='{"x-csrf-token": "..."}'` with the value from
  `get_csrf_token/0` on an ancestor element; `Plug.CSRFProtection`
  reads that header. With `hx-boost`, put it on an element that gets
  swapped, not on `<body>`, because boosting does not replace `<body>`.
- After a successful htmx mutation, respond with an `HX-Redirect` or
  `HX-Location` header, or with the fragment. The browser follows a
  plain 302 inside the request, so htmx never sees the redirect, and it
  swaps the whole redirected page into the target.
- By default htmx does not swap 4xx responses. Re-render an invalid
  form with status 200, or configure `htmx.config.responseHandling`
  once, project-wide.
(id: `phx-htmx`; severity: important; source: htmx docs — "Request Headers", "Response Headers", "Configuring Response Handling"; one-action rule is this standard)

Sub-rules:
- a non-GET htmx request without the CSRF header (id:
  `phx-htmx.csrf`; severity: critical; kind: defect)

## HEEx and components

- Never pass user-controlled data to `raw/1` or `{:safe, _}`. HEEx
  escapes by default, so keep it that way.
- Reusable markup is a function component with `attr`/`slot`
  declarations. Copy-pasted markup blocks are not.
- Wrap UI strings in `gettext` only when the project has a Gettext
  backend. A single-locale app writes plain text.
(id: `phx-heex`; severity: minor; source: `Phoenix.Component`, `Phoenix.HTML` — "raw/1")

Sub-rules:
- user-controlled data rendered through `raw/1` or `{:safe, _}` (id:
  `phx-heex.raw-user-data`; severity: critical; kind: defect)

## Tests

- Every new or changed action has a `ConnCase` test that asserts the
  status and the key content. Routes behind a pipeline plug also get a
  test without the required session or role.
- An action with an htmx branch has a test that sets
  `put_req_header(conn, "hx-request", "true")` and asserts the fragment
  and the response headers.
(id: `phx-conn-tests`; severity: important; source: Phoenix guides — "Testing Controllers")
