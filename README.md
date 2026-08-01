# composable-flutter

A Flutter experiment that turns annotated Dart widget functions into stateful
widgets and provides Compose-inspired state, remember, and effect primitives.

## Packages

- `packages/composable_annotation`: Public code-generation annotations.
- `packages/composable_flutter`: Composition, state, effect, and controller
  runtime primitives.
- `packages/composable_generator`: Collector/config/factory-based source
  generator.
- `sample`: Flutter application demonstrating the supported use cases.

See [`docs/architecture.md`](docs/architecture.md) for repository structure,
the generator pipeline, and runtime invariants.

## Example

```dart
@composable
Widget counter({int initialValue = 0}) {
  final count = rememberState(initialValue);

  return ElevatedButton(
    onPressed: () => count.value++,
    child: Text('${count.value}'),
  );
}
```

Running build_runner generates a `Counter` widget that owns the composition
lifecycle and delegates its build to the annotated function.

```bash
cd sample
fvm dart run build_runner build
fvm flutter run
```
