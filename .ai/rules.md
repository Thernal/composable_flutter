# Composable Flutter — AI Coding Rules

Flutter packages for writing annotated Dart functions that generate stateful
widgets and use Compose-inspired runtime primitives.

## Working agreement

- Reply in the user's language. Keep code, identifiers, comments, documentation,
  and commit messages in English.
- Do not commit unless the user explicitly asks.
- Preserve unrelated user changes. Never discard or rewrite them silently.
- Prefer the smallest change that follows the existing architecture.
- Before editing, run `git status --short --branch` and inspect nearby code.
- Use FVM for every Dart and Flutter command.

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

## Generator architecture

The generation pipeline has three responsibilities:

1. A collector reads analyzer elements and annotations.
2. Immutable config objects represent everything needed for generation.
3. A factory emits code from config objects without querying analyzer elements.

Keep analyzer-specific logic out of factories. Keep emitted Dart null-safe and
format output through the existing emitter. Changes to generated widget output
must include or update generator tests and regenerate sample `.g.dart` files.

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

## Commits

- Commit only after an explicit user request.
- Split commits by coherent concern; do not mix runtime, generator, sample, and
  unrelated documentation changes when they can stand independently.
- Use a single-line Conventional Commit message in imperative mood, lower-case,
  English, without a trailing period, and no longer than 72 characters.
- Preferred prefixes are `feat:`, `fix:`, `refactor:`, `docs:`, `test:`,
  `build:`, `chore:`, `perf:`, and `style:`. Add a scope when useful.
- Mark breaking public API changes with `!` before the colon.
- Do not add assistant attribution, `Co-Authored-By`, or generated-with trailers.
- Present the intended commit split before creating commits.

## Do not

- Bypass the collector/config/factory boundary in generator code.
- Put analyzer elements or annotation readers into generation config objects.
- Introduce runtime implementation into the sample application.
- Add build output, SDK caches, IDE state, or local machine paths to Git.
- Manually modify generated files instead of changing the generator source.
- Hide failed verification or unresolved lifecycle concerns.
