# Composable Flutter — AI Coding Rules

Flutter packages for writing annotated Dart functions that generate stateful
widgets and use Compose-inspired runtime primitives.

Rules are split by topic. Read the file matching the task, not all of them:

| Topic | Read |
|---|---|
| Package layout, dependency direction, generator pipeline, runtime invariants, lint/format conventions, verification commands | `docs/architecture.md` |
| Knowledge graph orientation, risk levels, adding abstractions/dependencies, doc/skill feedback, local workspace, commits | `.ai/workflow.md` |
| Step-by-step checklists: implementation, new capability, commit, release, review | `.ai/checklists.md` |
| Codebase topology and cross-file relationships | `graphify-out/` (see `.ai/workflow.md` → Knowledge Graph Orientation) |

`.ai/` holds agent-only operating instructions: how to work in this repo, not
what the repo is. Domain/architecture knowledge a human contributor would
also want belongs in `docs/`, referenced from here rather than duplicated —
see `docs/architecture.md`.

This file holds only what must hold regardless of task: the working agreement
and the hard "Do not" guardrails below.

## Working agreement

- Reply in the user's language. Keep code, identifiers, comments, documentation,
  and commit messages in English.
- Do not commit unless the user explicitly asks.
- Preserve unrelated user changes. Never discard or rewrite them silently.
- Prefer the smallest change that follows the existing architecture.
- Before editing, run `git status --short --branch`, orient through the
  knowledge graph (`.ai/workflow.md` → Knowledge Graph Orientation), then
  inspect nearby code.
- Use FVM for every Dart and Flutter command.
- If a project pattern is unknown or the context is unclear, do not invent one
  silently: search for existing examples first, state assumptions, and offer a
  short list of options with tradeoffs instead of guessing.
- Every non-trivial final response should include: what changed, which files,
  what was verified (commands run), and any risks or skipped checks. For code
  changes, add a short rationale and note alternatives that were considered
  and not used.

## Do not

- Bypass the collector/config/factory boundary in generator code.
- Put analyzer elements or annotation readers into generation config objects.
- Introduce runtime implementation into the sample application.
- Add build output, SDK caches, IDE state, or local machine paths to Git.
- Manually modify generated files instead of changing the generator source.
- Hide failed verification or unresolved lifecycle concerns.
