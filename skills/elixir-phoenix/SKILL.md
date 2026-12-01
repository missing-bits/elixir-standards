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
  into another context's schemas to change them. One exception: a
  health-check endpoint may probe the `Repo` directly.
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
- A param used outside a changeset (passed to a context function,
  interpolated) is matched for its shape in the action head:
  `%{"email" => email}) when is_binary(email)`. Phoenix answers a failed
  head match with 400. Unchecked, `email[]=x` reaches a string function
  as a list and the response is a 500.
(id: `phx-param-shape`; severity: minor; source: `Phoenix.ActionClauseError`)
- An action that needs no login and sends mail per request (a login
  link, a password reset) is throttled per recipient. Unthrottled,
  anyone floods a mailbox and spends the sender's quota and reputation.
(id: `phx-unthrottled-mail`; severity: important; source: this standard)
- Such an action answers the same whether or not the account exists,
  timing included: mail sent inside the request only for a known
  address tells which addresses have accounts.
(id: `phx-account-enumeration`; severity: important; source: this standard)

## htmx requests

Applies when the front end uses htmx. Rules `phx-htmx`, `phx-htmx.csrf`:
[reference/htmx.md](reference/htmx.md).

## HEEx, components and forms

Escaping, function components, gettext, and browser constraints that
match the changeset. Rules `phx-heex`, `phx-heex.raw-user-data`,
`phx-form-constraints` and its sub-rules:
[reference/heex.md](reference/heex.md).

## Generator output

Generated code meets the standard like any other; which scaffolding to
delete and which to keep. Rules `phx-unused-scaffolding`,
`phx-unused-scaffolding.broken`:
[reference/generators.md](reference/generators.md).

## Tests

- Every new or changed action has a `ConnCase` test that asserts the
  status and the key content. Routes behind a pipeline plug also get a
  test without the required session or role.
- An action with an htmx branch has a test that sets
  `put_req_header(conn, "hx-request", "true")` and asserts the fragment
  and the response headers.
(id: `phx-conn-tests`; severity: important; source: Phoenix guides — "Testing Controllers")
