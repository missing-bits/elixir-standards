# Collections and slow work

Part of the `elixir-phoenix-liveview` skill. Cite rules in review findings as
`(standard: elixir-phoenix-liveview, rule: <id>)`.

- A collection that is large or grows without bound is rendered with
  `stream/4` into a `phx-update="stream"` container; container and
  items carry DOM ids. A list assign stays in process memory for the
  life of the page. Streamed items leave the server after the render,
  so a count or total over them is its own assign.
(id: `lv-streams`; severity: important; source: `Phoenix.LiveView` — "stream/4")
- Slow queries and external calls run in `assign_async/3` or
  `start_async/3`, never inline in `mount/3` or `handle_event/3`. The
  function captures the values it needs, never `socket`, which would be
  copied whole into the task.
(id: `lv-async`; severity: important; source: `Phoenix.LiveView` — "Async Operations")
- A `Phoenix.LiveComponent` is justified only by state and events of
  its own. For code organization, use a function component.
(id: `lv-live-component`; severity: minor; source: `Phoenix.LiveComponent` — "Functional components or live components?")
