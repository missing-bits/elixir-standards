# Generator output

Part of the `elixir-phoenix` skill. Cite rules in review findings as
`(standard: elixir-phoenix, rule: <id>)`.

Generated code is held to this standard like hand-written code: what
the gate reports in it (Credo, the formatter) is fixed in the commit
that adds it. Structure is included: a generator is a quick starting
point, and its output is rewritten where a rule asks (a generated
action that carries context flow falls under `phx-thin-controllers`).

`phx.gen.auth` accepts e-mail addresses its own `type="email"` inputs
refuse (`phx-form-constraints`): tighten the changeset or loosen the
inputs.

Delete generator output written for a stack the project does not
have: components styled for a CSS framework the project lacks, the
`live_view`/`channel` helpers in the `*Web` module of an app without
LiveView or channels. Keep, restyled, the core components other
generators call (`input`, `button`, `header`, `icon`, `table`, `list`):
`phx.gen.auth` and `phx.gen.html` templates do not compile without
them. Scaffolding that is reachable but broken (a
flash component styled for another framework) is rewritten, not kept.
Other unused generated code (a telemetry metric, a layout attribute)
is not a finding under this rule.
(id: `phx-unused-scaffolding`; severity: minor; source: this standard)

Sub-rules:
- reachable scaffolding that renders broken in the project's stack
  (id: `phx-unused-scaffolding.broken`; severity: important)
