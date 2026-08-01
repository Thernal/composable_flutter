# Workflow

Companion to `.ai/rules.md`. How the agent should operate on this repo — read
the section matching the situation, not the whole file every time.

## Knowledge Graph Orientation (graphify)

This repo has a local knowledge graph at `graphify-out/` (git-ignored, rebuilt
on demand, no LLM/API cost for Dart/code files). It replaces the old static
`.ai/repo-map.md`, which is retired — query the graph instead of reading a
snapshot file. This rule applies to any agent working in this repo, not only
Claude Code — don't duplicate it into a tool-specific file (`CLAUDE.md`,
`AGENTS.md`, etc.); those stay one-line pointers to `.ai/rules.md`.

- If `graphify-out/` doesn't exist yet, build it once with `graphify update .`
  before relying on it.
- For "where/what/how does X work" questions, query the graph before bulk-
  scanning or grepping the repo:
  - `graphify query "<question>"` for broad context.
  - `graphify path "<A>" "<B>"` to trace how two things connect.
  - `graphify explain "<concept>"` for a focused node.
  - `graphify-out/GRAPH_REPORT.md` for a plain-language overview when the
    above don't surface enough.
  - `graphify-out/wiki/index.md`, if present, for broad navigation instead of
    raw source browsing.
- Use the graph to find the relevant files, then open only those to confirm
  current behavior before editing — don't bulk-read unrelated packages to
  rebuild context the graph already gives you.
- The graph is a snapshot. Check `graphify-out/GRAPH_REPORT.md` → "Graph
  Freshness" commit against `git rev-parse HEAD`; for any area changed since
  that commit, trust the working tree over the graph.
- After a non-trivial code change, run `graphify update .` to keep it current
  (AST-only, no API cost).

## Risk levels

- Low risk: docs, comments, sample tweaks, isolated non-public helper changes.
- Medium risk: non-breaking changes to collector/config/factory internals,
  new widgets or annotations that don't change existing generated output.
- High risk: changes to generated code shape, the `Composition`/slot lifecycle
  (`remember`, `rememberState`, effects, disposal), or any public API in
  `composable_annotation`/`composable_flutter`/`composable_generator`.
- For high-risk changes, outline the approach before implementing, and call
  out what regenerating `.g.dart` output and existing consumers would need.

## Change strategy

- Do not add a new abstraction, wrapper, or dependency by default; first check
  whether an existing runtime primitive, generator helper, or Dart/Flutter API
  already covers the need.
- If a new abstraction or dependency still looks necessary, present a short
  option list with rationale (and, for dependencies, alternatives considered
  and risk) before implementing it, unless the user already asked for the
  direct implementation.
- Avoid wrappers that only pass through an existing API's parameters.

## Doc feedback loop

- If something in `.ai/rules.md`, `docs/architecture.md`, `.ai/workflow.md`, or
  `.ai/checklists.md` turns out stale or wrong, or a documented rule would
  have prevented a mistake made mid-task, propose the specific fix as part of
  the final report rather than silently working around it.

## Skill extraction

- Watch for a pattern learned mid-session that's narrow, non-obvious, and
  reusable: an analyzer/`source_gen`/`build_runner` quirk, a recipe for a
  specific kind of collector/config/factory addition, a recurring way to
  structure a new sample screen, a debugging technique for a composition
  lifecycle bug — anything a future session would otherwise have to
  re-derive from scratch.
- Don't inline that depth into `.ai/rules.md`, `.ai/workflow.md`, or
  `.ai/checklists.md` — those stay short, always-loaded operating
  instructions. Don't inline it into `docs/architecture.md` either — that
  stays a stable reference, not a scratchpad for one-off war stories. A
  narrow, non-obvious deep-dive belongs in its own Skill instead, loaded only
  when relevant.
- Propose it as a new file at `.claude/skills/<kebab-name>/SKILL.md`:
  YAML frontmatter with `name` and a `description` that states concretely
  when to trigger it (the situations/phrases that should surface it), then a
  body with the actual how-to/gotcha.
- Treat this as a suggestion requiring confirmation, same as any other new
  abstraction (see Change strategy above) — propose the exact file content
  in the final report rather than creating it unprompted, unless the user
  already asked for a skill directly in this session.
- One skill per distinct concern; don't fold unrelated recipes into one file.

## Local workspace

- `.misc/` is gitignored and never committed. Use it by default (without
  being asked) for local, non-shareable material: a design/implementation
  plan for a non-trivial task, or a review/analysis report of existing code.
- Keep filenames dated and topic-named, e.g. `.misc/plans/YYYY-MM-DD-topic.md`.
- Do not put this kind of working note in `.ai/`, `README.md`, or package
  docs — those are shared conventions, not scratch space.

## Commits

- Commit only after an explicit user request.
- Split commits by coherent concern; do not mix runtime, generator, sample, and
  unrelated documentation changes when they can stand independently. One
  logical change per commit — don't mix a refactor with a behavior change.
- Use a single-line Conventional Commit message in imperative mood, lower-case,
  English, without a trailing period, and no longer than 72 characters.
- Preferred prefixes are `feat:`, `fix:`, `enhance:`, `refactor:`, `docs:`,
  `test:`, `build:`, `chore:`, `perf:`, and `style:`. Add a scope when useful,
  e.g. `feat(generator):`, `fix(runtime):`.
- Type boundaries: `fix` = broken behavior corrected; `enhance` = working
  behavior made better (perf, ergonomics, output quality) without being a new
  capability; `refactor` = no observable change at all; `feat` = new public
  capability. Picking the wrong one blurs the history's signal.
- Default to a single-line subject with no body. Add a body only when the
  user explicitly asks for more detail, or the change is non-obvious enough
  that the subject alone can't summarize it.
- Mark breaking public API changes with `!` before the colon.
- Do not add assistant attribution, `Co-Authored-By`, or generated-with trailers.
- Present the intended commit split before creating commits.
- Branch names, when created, follow `type/kebab-case-description` using the
  same prefixes as commits (e.g. `feat/derived-state-batching`,
  `fix/effect-disposal-order`).
- When a package's version is bumped, update its `CHANGELOG.md` in the same
  change (see `.ai/checklists.md` → Release Checklist).
