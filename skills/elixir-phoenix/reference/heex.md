# HEEx, components and forms

Part of the `elixir-phoenix` skill. Cite rules in review findings as
`(standard: elixir-phoenix, rule: <id>)`.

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

## Forms

A field's browser constraint (`type="email"`, `type="url"`, `min`,
`max`, `step`, `pattern`, `maxlength`, `required`) and its changeset
validation state the same rule. Where they differ, the server is the
stricter or equal one, and a test covers a value on which they would
disagree: ConnCase posts params and never runs the browser's check, so
nothing else notices. A value the server accepts and the form cannot
submit is data nobody can edit, or an account that cannot log in.
(id: `phx-form-constraints`; severity: minor; source: HTML standard — "Constraint validation"; the same-rule requirement is this standard)

Sub-rules:
- the mismatch is on a field the user fills that holds a login
  identifier or another value they must type again (id: `phx-form-constraints.identifier`; severity: important)
- a control the user does not fill (display-only, a password-manager
  hint) carries a constrained type. The `hidden` attribute does not
  exempt it; only `type="hidden"`, `disabled` and `readonly` do. An
  invalid value blocks the submit and shows nothing
  (id: `phx-form-constraints.unfilled-control`; severity: important)
