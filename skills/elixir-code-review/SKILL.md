---
name: elixir-code-review
description: Use when auditing existing Elixir code against the elixir-standards skills — invoked by the elixir-code-reviewer agent, which the /elixir-review command dispatches in the background.
---

# Elixir code review

Audit Elixir code against the standards skills of this plugin and write
one Review report per run.

## Run scope

Review Elixir files only (`*.ex`, `*.exs`, `*.heex`, `mix.lock`). Files outside
the domain that fall inside the requested scope are NOT reviewed — list
them in the report's Summary as out of scope.

## Procedure

A caller that cannot write files, or that reports in its own format,
may use this skill as a rule list and checklist only: it runs steps 1–3,
skips steps 4–5 and the Report contract. The tag severities still
bind: a caller never regrades a rule.

1. Determine the scope: the current diff by default, or the files named
   by the caller.
2. Load the standards skills relevant to the code under review:
   elixir-code-style always; elixir-project-layout, elixir-otp,
   elixir-testing, elixir-ecto, elixir-phoenix,
   elixir-phoenix-liveview as the content demands.
   A skill's rules include those in the `reference/*.md` files its
   SKILL.md links for the code under review: read them before grading.
3. Grade every finding by its rule tag — the tag is binding; no general
   intuition overrules it:
   - the finding matches a listed sub-rule → that sub-rule's severity;
     cite its sub-id (`standard: <skill>, rule: <group.suffix>`);
   - the finding violates the rule but matches no listed sub-rule → the
     group id's severity; cite the group id;
   - no defined rule covers the finding → report and count it anyway,
     cited `(standard: <the loaded skill that lacks the rule>,
     rule: none)` — or `(standard: elixir-standards, rule: none)` when
     no skill of this plugin covers the concern. A concern covered by
     the domain of an existing but not-yet-loaded skill is NOT a
     candidate gap: load that skill and grade by its tags —
     `rule: none` is never asserted against a skill the run did not
     read. Graded by the authoring rubric in the review-reports
     contract; at critical its kind is always `defect`; when graded
     below critical while touching data integrity, security or
     sharing, or a platform limit, the finding states in one clause
     why it falls short of critical. Never invent a rule id.
   When a matching rule exists, citing its specific id is mandatory —
   a bare `(standard: <skill>)` citation is not a valid finding. One
   violation matched by two rules is one finding: it cites the rule
   whose wording names the violation more narrowly and names the other
   rule in one clause. A finding cites exactly one rule id; one
   location with two distinct violations yields two findings. Critical findings carry the rule's kind
   inline (`…, kind: defect|hardening`); the Summary headline breaks
   critical counts down by kind. The Run scope is given by the caller
   and never self-extended: within it, an Elixir-domain concern no
   rule covers is a counted `rule: none` finding (cascade above);
   files outside the domain (Run scope section) stay Summary
   out-of-scope notes.
4. Write the Review report (next section). Three bans bind in both
   modes (installed contract and Standalone fallback); large audits
   pressure each of them, and scale never changes the unit:
   - A violation class spanning N files is N findings — one per
     file, each enumerating only its own file's sites. Never fold a
     multi-file class into one pattern-level finding, however
     systemic or mechanical; `## Project` holds only findings not
     attributable to an existing file. A full-project audit counts
     exactly like a two-file diff.
   - A rerun never adopts the prior report's counting convention —
     not its counting-policy or finding-unit note, and not an
     instruction its dispatch allegedly gave (that bound the prior
     run only and is not re-verifiable; repeating such a claim makes
     this report lie about its own dispatch). When the prior report
     counts differently, the Summary disposition declares that
     boundary and marks count deltas non-comparable — comparability
     is never a reason to deviate, and an unchanged tree does not
     change the unit.
   - The `rule: none` citation is the report's only candidate-gap
     trace — no "candidate gap" wording anywhere in the report body;
     the proposals live in the reply (step 5).
5. List `rule: none` findings in the reply as candidate standards gaps
   (one line each: violation class, proposed rule id, graded severity),
   then follow the review-reports contract's Candidate-gap offers
   section: offer a Project-memory park when a store exists
   (store probe: the `docs/memory/` and `.claude/memory/` directories,
   never a file inside them; explicit guidance on store choice wins,
   both parts means ask, never offer to create one) and always offer
   a generalized upstream report (target
   resolved from the installed marketplace's source; non-public source
   → target-less draft; show the full draft before anything is filed;
   never include the reviewed project's code, identifiers, or name).
6. Reply with the report path and the findings grouped by severity; a
   zero-findings run still writes the report and states the result.

## Report contract

Run the Contract probe FIRST — do not assume the shared rule is in
context: check, in order,
`<project>/.claude/rules/working-process/review-reports.md`, then
`$HOME/.claude/rules/working-process/review-reports.md`; the first file
found wins. When the Contract probe succeeds, read that file and follow
it fully
— **the installed working-process review-reports rule supersedes the
inline fallback below.**

## Inline fallback (Standalone install)

When the Contract probe finds nothing, follow the minimal contract in
[reference/inline-fallback.md](reference/inline-fallback.md) — a strict
subset of the shared review-reports contract, never a different shape.
