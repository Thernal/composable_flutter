# composable_flutter

Runtime primitives used by generated composable widgets.

```dart
@composable
Widget counter() {
  final count = rememberState(0);
  final controller = rememberTextEditingController();

  return Column(
    children: [
      TextField(controller: controller),
      ElevatedButton(
        onPressed: () => count.value++,
        child: Text('${count.value}'),
      ),
    ],
  );
}
```

Available primitives:

- `remember`
- `rememberState`
- `rememberDerivedState`
- `mutableStateOf`
- `derivedStateOf`
- `rememberUpdatedValue`
- `disposableEffect`
- `launchedEffect`
- `sideEffect`

Controller helpers such as `rememberTextEditingController`,
`rememberFocusNode`, and `rememberScrollController` are ordinary Dart
functions built on top of `remember`.

`MutableStateValue<T>` is writable, while `StateValue<T>` is the read-only
contract. `DerivedStateValue<T>` tracks every `StateValue` read by its
calculation and notifies its consumers only when the calculated result changes.
Use `rememberState` and `rememberDerivedState` inside a composable. The raw
`mutableStateOf` and `derivedStateOf` factories are also available when state
ownership and disposal are managed manually.

Remember and effect calls must execute synchronously during composition and
must keep a stable call order between builds.
