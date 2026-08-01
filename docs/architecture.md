# Architecture

Domain and architecture knowledge for this repository — for anyone working in
it, human or AI. Read before a non-trivial code change; skip if the task is
purely docs/workflow. AI agents: this is referenced from `.ai/rules.md`; the
`.ai/` files hold agent-only operating instructions and point here for the
actual domain knowledge instead of duplicating it.

## Repository structure

- `packages/composable_annotation` contains public annotations only. It must stay
  lightweight and must not depend on the runtime or generator.
- `packages/composable_flutter` contains the runtime used by generated widgets:
  composition slots, state values, effects, and controller helpers.
- `packages/composable_generator` contains the `source_gen` builder. Generic
  generation abstractions belong in `lib/src/core`; composable-specific
  collection, configuration, and emission belong in
  `lib/src/builders/composable`.
- `sample` demonstrates public APIs. Keep examples separated by use case and do
  not place reusable runtime or generator implementation in the sample.

Preserve this dependency direction:

```text
composable_annotation <- composable_generator
composable_annotation <- sample
composable_flutter    <- sample
composable_generator  <- sample (dev dependency)
```

The runtime must not depend on the generator, and the annotation package must
not depend on either package.

Naming and placement patterns:

- Runtime primitives live under `packages/composable_flutter/lib/src/runtime/`,
  one concern per file (`composition`, `effects`, `remember`, `state_value`, ...).
- Generator-generic logic lives under `packages/composable_generator/lib/src/core/`;
  composable-specific logic lives under `.../src/builders/composable/`. A new
  annotation family gets its own sibling directory under `src/builders/<family>/`,
  reusing `src/core/` rather than duplicating it.
- Sample screens live under `sample/lib/screens/`, one screen per use case, each
  with its generated `.g.dart` sibling; shared sample widgets live in `sample/lib/widgets/`.
- Each package's public entry point is a single top-level file that only
  re-exports from `src/` (`composable_annotation.dart`, `composable_flutter.dart`,
  `composable_generator.dart`, `builder.dart`) — implementation does not belong there.

## Generator architecture

The generation pipeline has three responsibilities:

1. A collector reads analyzer elements and annotations.
2. Immutable config objects represent everything needed for generation.
3. A factory emits code from config objects without querying analyzer elements.

Keep analyzer-specific logic out of factories. Keep emitted Dart null-safe and
format output through the existing emitter. Changes to generated widget output
must include or update generator tests and regenerate sample `.g.dart` files.

Scaling notes (not adopted; revisit only if these problems actually appear):
a per-config hash cache that skips full analyzer resolution when a file's
annotation-relevant content hasn't changed pays off once the package has many
files and resolution cost dominates build time, but requires replacing
`SharedPartBuilder` with a custom `Builder` — a public-shape change, so treat
it as high risk (see `.ai/workflow.md` → Risk levels for what that means in
practice). Splitting `composable_generator` into a shared core package plus
one package per annotation family only pays off once a second,
independently-versioned family actually exists; until then the existing
`src/core/` + `src/builders/<family>/` sibling-directory split is the right
amount of ceremony.

## Runtime invariants

- Each generated widget instance owns exactly one `Composition` and disposes it
  with the generated `State` object.
- Slot-based calls such as `remember`, `rememberState`, and effects must execute
  synchronously during composition and keep a stable call order across builds.
- `StateValue<T>` is read-only, `MutableStateValue<T>` is writable, and
  `DerivedStateValue<T>` is calculated state.
- State reads during composition participate in dependency tracking.
- Derived state invalidates consumers only when its calculated value changes.
- Values and subscriptions owned by a composition must be disposed when their
  slot leaves composition or when the composition itself is disposed.
- Effects run after composition commits. Effect cancellation is cooperative and
  must remain safe when a generated widget is disposed.
- Controller helpers must be ordinary public functions built from runtime
  primitives rather than special generator cases.
- The stable-call-order rule above is relaxed exactly once per position, only
  in debug/profile builds, right after a hot reload (`Composition.
  markReassembled()`, called from generated `State.reassemble()`); see
  `packages/composable_flutter/README.md` → "Hot reload tolerance".
- `remember`/effect key equality special-cases `NaN` and signed zero; see
  `packages/composable_flutter/README.md` → "Key equality".
- The generated `build()` method always passes `context:` into
  `Composition.compose`, regardless of whether the `@composable` function
  declares its own `BuildContext` parameter; see `packages/composable_flutter/
  README.md` → "Ambient `BuildContext`".

## Dart and Flutter conventions

- Follow `flutter_lints` and existing package analysis options.
- Use `dart format` through FVM; do not hand-format generated output.
- Prefer explicit public API names and typed values over dynamic behavior.
- Avoid new dependencies when existing Dart, Flutter, analyzer, or source_gen
  APIs are sufficient.
- Keep reusable public APIs documented when their ownership or lifecycle is not
  obvious.
- Do not edit generated `.g.dart` files manually. Regenerate them with
  build_runner.

## Verification

Run the smallest relevant checks first, then broaden when shared behavior or
generated output changes.

Runtime package:

```bash
cd packages/composable_flutter
fvm flutter analyze
fvm flutter test
```

Generator package:

```bash
cd packages/composable_generator
fvm flutter analyze
fvm flutter test
```

Sample generation and validation:

```bash
cd sample
fvm dart run build_runner build
fvm flutter analyze
fvm flutter test
```

If build_runner reports stale cached paths after a local package file is removed,
run `fvm flutter clean`, restore dependencies with `fvm flutter pub get`, and
then rebuild. Do not report completion with unresolved analyzer or test failures.
