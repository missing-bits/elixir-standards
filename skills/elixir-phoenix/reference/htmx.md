# htmx requests

Part of the `elixir-phoenix` skill. Cite rules in review findings as
`(standard: elixir-phoenix, rule: <id>)`.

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
