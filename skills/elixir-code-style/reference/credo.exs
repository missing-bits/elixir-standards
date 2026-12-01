# .credo.exs at the project root. Commit it only when a check must be
# enabled or tuned; without it Credo runs its defaults.
#
# `extra:` adds checks on top of the default set instead of replacing it.
# Run with `mix credo --strict` so low-priority issues are reported too.
%{
  configs: [
    %{
      name: "default",
      checks: %{
        extra: [
          # Off by default; flags String.to_atom/1 (rule style-dynamic-atoms).
          {Credo.Check.Warning.UnsafeToAtom, []}
        ]
      }
    }
  ]
}
