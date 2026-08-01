# Checklists

Companion to `.ai/rules.md`, `docs/architecture.md`, and `.ai/workflow.md`. Use
the checklist matching the task; skip the rest.

## Implementation Checklist

1. Identify the correct package and layer; orient with `graphify query "..."`
   (`.ai/workflow.md` → Knowledge Graph Orientation) instead of scanning the repo.
2. Read neighboring files and match existing naming, imports, and patterns.
3. Preserve the dependency direction between the three packages.
4. Reuse existing runtime/generator primitives before adding new ones
   (`.ai/workflow.md` → Change strategy).
5. Keep the change narrow; avoid unrelated cleanup.
6. Regenerate `.g.dart` files and update generator tests when generated output changes.
7. Run the smallest relevant verification command, then broaden if shared
   behavior changed (`docs/architecture.md` → Verification).

## New Annotation / Generator Capability Checklist

1. Confirm no existing annotation, collector, or factory already covers the behavior.
2. Add the annotation to `composable_annotation` only if it's genuinely new public surface.
3. Add collector logic under `composable_generator/lib/src/builders/composable/`
   (or a new sibling family directory), keeping analyzer-only logic there.
4. Extend or add config objects so the factory needs no further analyzer access.
5. Emit through the existing `code_emitter.dart` conventions.
6. Add generator tests and a sample screen (or extend an existing one) demonstrating
   the new capability.
7. Regenerate `sample/lib/**/*.g.dart` and run `fvm flutter analyze` + `fvm flutter test`
   across all three packages.

## Commit Checklist

Use only when the user explicitly asks to commit; otherwise present the split as a
suggestion (`.ai/workflow.md` → Commits).

1. Group the diff into the smallest coherent commits, one concern per commit.
2. Keep runtime, generator, sample, and docs changes in separate commits when they
   can stand alone.
3. Stage by hunk when a single file mixes concerns.
4. Write single-line, imperative, lower-case Conventional Commit messages within
   72 characters; pick the type by boundary (`fix` vs `enhance` vs `refactor` vs
   `feat` — see `.ai/workflow.md` → Commits), not by habit.
5. Mark breaking public API changes with `!`.
6. No assistant authorship trailers (`Co-Authored-By`, "generated with", etc.).
7. Present the planned split (`<type>: <message>` + files) before committing.

## Review Diff Template

Use this shape when summarizing a non-trivial change, in a PR description or a
final report:

```text
Description:
- What changed.

Rationale:
- Why this approach fits the existing architecture.

Alternatives considered:
- Other approaches and why they were not used.

Verification:
- Commands run and results.
- Any checks skipped and why.

Risk:
- Behavior, lifecycle, or generated-output risk that remains.
```

## Release Checklist (per package)

1. Verify the package in isolation (`fvm flutter analyze` + `fvm flutter test`)
   before bumping anything.
2. Bump `version:` in the package's `pubspec.yaml`.
3. Replace the stub/TODO or accumulated `## [Unreleased]`-style notes in
   `packages/<pkg>/CHANGELOG.md` with a dated entry for the new version
   (Keep a Changelog style: `## [X.Y.Z] - YYYY-MM-DD`, bullets grouped by
   Added/Changed/Fixed).
4. If the change is breaking, say so explicitly in the changelog entry and mark
   the commit subject with `!`.

## Security Review Checklist

1. No secrets, credentials, or tokens added to any package or the sample.
2. No hand-edited generated (`.g.dart`) files.
3. No local machine paths, IDE state, or build output committed.

## Correctness/Performance Review Checklist (Composition & generated code)

1. Slot call order (`remember`, `rememberState`, effects) stays stable across rebuilds.
2. Every value/subscription owned by a composition is disposed on scope exit or
   composition disposal.
3. Effects only run after composition commits; cancellation stays cooperative.
4. Derived state invalidates consumers only when its computed value actually changes.
5. Generated code stays null-safe and formatted through the existing emitter.
