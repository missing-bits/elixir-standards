# Inline fallback (Standalone install)

Part of the `elixir-code-review` skill.

When the Contract probe finds nothing, this minimal contract applies —
a strict subset of the shared review-reports contract, never a
different shape:

- **Location**: the directory the run resolved: `docs/code-review/`, or
  a ticket directory's `code-review/`. The dispatch prompt names it;
  with no prompt, `<project-root>/docs/code-review/`. Create the
  directory if absent (the first-create mode question belongs to
  working-process's process-artifacts rule and is absent in a
  Standalone install).
- **Filename**: `<YYYY-MM-DD>-<scope-slug>-<runid>.md` — the date is
  today's date as the session knows it, and `runid` is 8 lowercase hex
  characters the run's owner generates itself. Generating a filename
  never runs a shell command and never prompts the developer. Never
  overwrite an existing report: on a collision, generate a new runid
  and retry.

- **Frontmatter**: `ticket` (from context or branch, else `none`; never
  block on a question), `standards: elixir-standards`,
  `findings: { critical: N, important: N, minor: N }` — the counts MUST
  equal the body.
- **Body**: a Summary section (scope reviewed, out-of-scope files,
  headline counts); a `## Project` section FIRST when findings are
  not attributable to an existing file (same severity subsections as
  a file section; ordered by rule id, `rule: none` last by
  violation-class name); then per-file sections
  with Critical → Important → Minor subsections, line-ascending
  within a subsection; omit no-findings files and empty severity
  sections; a zero-findings run still writes the document. A finding
  is one violation class in one file (or at project level), its body
  enumerating every violating site, anchored by its first site; it
  cites exactly one rule id.
- Never stage or commit the report — committing is the developer's
  per-report decision.
- No git root, or the file cannot be written → emit the full report in
  the reply and state why no file was written.
- Grading: by the rule tags via the cascade in step 3 — sub-rule →
  group → `rule: none` graded by the authoring rubric:
  - **critical** — a defect that corrupts data, breaks security or
    sharing, or blows a platform limit on a bulk path;
  - **important** — violates a standard in a way that forces rework or
    hides bugs;
  - **minor** — naming, style, documentation.
  Specific-id citations are mandatory; `rule: none` at critical is
  always `kind: defect`.
- Critical findings carry `kind:` inline and the Summary breaks critical
  counts down by kind.
- The candidate-gap listing and both offers (memory park, upstream
  report) apply in full exactly as in step 5 — they are reply behavior
  and do not depend on the shared contract being installed.
