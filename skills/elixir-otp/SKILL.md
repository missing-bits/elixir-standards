---
name: elixir-otp
description: Use when adding or reviewing processes in an Elixir application — deciding whether a process is warranted, the supervision tree in application.ex, GenServer design, Task concurrency, Registry naming, and periodic background work.
---

# OTP processes and supervision

Cite rules in review findings as `(standard: elixir-otp, rule: <id>)`.
Idioms belong to elixir-code-style, releases to elixir-project-layout,
testing processes to elixir-testing. Example: [reference/genserver.ex](reference/genserver.ex).

## When a process is warranted

- Start a process only for a runtime property: state that outlives a
  request, concurrent work, or a failure to isolate. Never use one to
  group functions; pure logic stays in a plain module.
(id: `otp-process-warranted`; severity: important; source: Elixir guides — "Process-related anti-patterns" (Code organization by process); `GenServer` — "When (not) to use a GenServer")

## Everything under a supervisor

- Every process doing work that matters runs in the supervision tree;
  no bare `spawn/1`, `Task.start/1` or `Agent.start/1` for it.
- Fire-and-forget work goes through `Task.Supervisor`. From a
  GenServer, use `Task.Supervisor.async_nolink/2`: a crash in a
  `Task.async/1` task kills the linked caller as well.
(id: `otp-supervised`; severity: important; source: Elixir guides — "Process-related anti-patterns" (Unsupervised processes); `Task` — "Dynamically supervised tasks")

## The supervision tree

- `Application.start/2` starts one supervisor and returns it, nothing
  more. Children are listed in dependency order: they start top to
  bottom and stop in reverse, so `Repo`, `Registry` and
  `Task.Supervisor` precede their users and the endpoint comes last.
- `:one_for_one` by default; `:rest_for_one` when later children need
  an earlier one, as it restarts that child and all after it.
  Processes started on demand go under a `DynamicSupervisor`.
- A child that must not run in some environment (a scheduler in
  tests) is switched by application config read in `start/2`, never by
  `Mix.env()`: Mix is not available in a release.
(id: `otp-supervision-tree`; severity: important; source: `Supervisor` — "Strategies", "Start and shutdown"; Elixir guides — "Supervision trees and applications", "Dynamic supervisors"; `Mix.env/0`; strategy choice is this standard)

## Expected external failures are values

- A process talking to a device, a port or a remote server treats an
  unreachable or slow peer as `{:error, reason}`: it logs and retries
  with backoff (`Process.send_after/3`) instead of crashing.
- A supervisor allows 3 restarts in 5 seconds by default, then exits
  and the failure climbs the tree. At the root it stops the
  application, and a release node shuts down with it.
(id: `otp-external-failures`; severity: critical; kind: hardening; source: `Supervisor` — "Supervisor strategies and options")

## GenServer shape

- Client API and callbacks live in one module; other modules call the
  API, never `GenServer.call/cast` on the process directly.
- `init/1` returns at once, because `start_link` and the supervisor's
  start-up wait for it. Connecting, loading or first syncing goes in
  `handle_continue/2`.
- `call` when the caller needs the result or back-pressure; `cast`
  only when a lost message is acceptable, as it always returns `:ok`.
(id: `otp-genserver-shape`; severity: important; source: `GenServer` — "Client / Server APIs", `c:GenServer.init/1`, `c:GenServer.handle_continue/2`, `GenServer.cast/2`; Elixir guides — "Process-related anti-patterns" (Scattered process interfaces))

## Single-process bottlenecks and call timeouts

- A GenServer handles one message at a time. A slow callback delays
  every caller, and a `GenServer.call/3` that waits longer than its
  timeout (5000 ms by default) makes the caller exit. The server still
  finishes the work.
- Slow I/O runs in a `Task.Supervisor` task whose result arrives in
  `handle_info/2`. A longer timeout is a commented choice; never
  `:infinity` on a call that waits for external I/O.
(id: `otp-no-blocking-callbacks`; severity: important; source: `GenServer` — `GenServer.call/3`; Elixir guides — "Process-related anti-patterns" (Code organization by process))

## Bounded concurrency

- Concurrent work over a collection uses `Task.async_stream/3` (or
  `Task.Supervisor.async_stream_nolink/4`) with an explicit
  `:max_concurrency` sized to what the peer tolerates. Mapping
  `Task.async/1` over an unbounded list is not allowed.
- An item over `:timeout` (5000 ms default) exits the caller; pass
  `on_timeout: :kill_task` to get `{:exit, :timeout}` for it instead.
(id: `otp-bounded-concurrency`; severity: important; source: `Task` — `Task.async_stream/3`)

## Naming dynamic processes

- Per-entity processes are named `{:via, Registry, {MyApp.Registry,
  key}}` on a `keys: :unique` registry, keyed by a string or integer.
  Dead processes drop out; a duplicate start returns
  `{:error, {:already_started, pid}}`, which the caller handles.
(id: `otp-registry-names`; severity: important; source: `Registry` — "Using in :via"; Elixir guides — "Code-related anti-patterns" (Dynamic atom creation))

Sub-rules:
- a process name built with `String.to_atom/1` from runtime input (id:
  `otp-registry-names.dynamic-atom`; severity: critical; kind: defect)

## Periodic work

- Recurring work (polling, sync, cleanup) is a supervised GenServer
  that schedules its next run with `Process.send_after/3` after the
  current one finishes, so runs never overlap.
- A job library is added only when a job must survive a restart, retry
  across restarts, or follow a cron calendar.
(id: `otp-periodic-work`; severity: minor; source: `GenServer` — "Receiving \"regular\" messages"; job-library threshold is this standard)
