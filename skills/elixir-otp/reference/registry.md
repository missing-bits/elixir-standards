# Naming dynamic processes

Part of the `elixir-otp` skill. Cite rules in review findings as
`(standard: elixir-otp, rule: <id>)`.

- Per-entity processes are named `{:via, Registry, {MyApp.Registry,
  key}}` on a `keys: :unique` registry, keyed by a string or integer.
  Dead processes drop out; a duplicate start returns
  `{:error, {:already_started, pid}}`, which the caller handles.
(id: `otp-registry-names`; severity: important; source: `Registry` — "Using in :via"; Elixir guides — "Code-related anti-patterns" (Dynamic atom creation))

Sub-rules:
- a process name built with `String.to_atom/1` from runtime input (id:
  `otp-registry-names.dynamic-atom`; severity: critical; kind: defect)
