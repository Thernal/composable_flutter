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
- `rememberSaveable`
- `disposableEffect`
- `launchedEffect`
- `sideEffect`
- `rememberFuture`
- `collectStreamAsState`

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

## Async helpers

`rememberFuture` runs a `Future<T> Function()` as a `launchedEffect` and
exposes its progress as `AsyncState<T>` (`AsyncLoading` / `AsyncData` /
`AsyncError`, a Dart 3 sealed class — switch on it exhaustively). The future
restarts, and the state resets to `AsyncLoading`, whenever `keys` change; a
result from a stale (superseded) key is discarded, never applied to state.

`collectStreamAsState` subscribes to a `Stream<T>` and exposes its latest
event as `StateValue<T>`, starting from `initialValue` until the first event
arrives. The `Stream` instance's identity is always an implicit key (in
addition to any `keys` you pass), so swapping the stream restarts the
subscription and resets to `initialValue`.

## Ambient `BuildContext`

The generated `build()` method always passes its `BuildContext` into
`Composition.compose(..., context: context)`, regardless of whether the
`@composable` function itself declares a `BuildContext context` parameter —
the same way `Key` is always available via `widget.key` whether or not the
function asks for it. Runtime helpers that need a `BuildContext` (for example
`rememberSaveable`) read it from `Composition.context` /
`ComposableRuntime.current.context` by default, so a composable does not have
to declare its own `context` parameter just to use them. `Composition.context`
throws a `StateError` if no context has ever been supplied to `compose`.

## `rememberSaveable`

Bridges `rememberState` to Flutter's `PageStorageBucket`, so the value
survives disposal and recreation of the composable's `State` (for example,
scrolling a widget out of a lazy list and back in). `identifier` is required:
every `rememberSaveable` call sharing one `BuildContext` needs a distinct one,
since `PageStorageBucket` otherwise cannot tell separate calls apart.

## Key equality (`remember`, `disposableEffect`, `launchedEffect`)

Keys are compared element-wise, with two numeric special cases carried over
from `==`'s IEEE-754 surprises:

- `double.nan` is treated as equal to another `double.nan` in the same
  position, so a `NaN`-valued key doesn't recreate the slot on every single
  build (`==` would otherwise say `NaN != NaN` forever, discarding and
  rebuilding the value each time).
- `0.0` and `-0.0` are treated as *different*, even though `0.0 == -0.0` is
  `true` in Dart — otherwise a real sign change on a `0.0`-valued key would
  silently fail to recreate the slot.

Everything else falls back to plain `==`.

## Hot reload tolerance

A hot reload can legitimately change what a call site produces — a rebuilt
composable might call `disposableEffect` where it used to call `remember` at
the same position. Outside of hot reload this is a real ordering bug (see
"Remember and effect calls ... stable call order" above) and throws a
`StateError`. Right after a hot reload, though, the generated
`State.reassemble()` calls `Composition.markReassembled()`, which makes the
*next* build tolerate exactly one such mismatch per affected position: the
stale slot (and everything positioned after it, since their meaning is no
longer reliable either) is disposed and replaced, instead of crashing. The
tolerance is consumed after that one build — a second, unrelated mismatch
without another hot reload throws normally again. This only ever engages in
debug/profile builds, since `reassemble()` is never called by the framework
in release builds.
