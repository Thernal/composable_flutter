import 'package:flutter/widgets.dart';

import 'composable_runtime.dart';
import 'effects.dart';
import 'remember.dart';
import 'state_value.dart';

/// A [rememberState] that reads its first value from the ambient
/// [PageStorageBucket] and writes every subsequent change back to it, so the
/// value survives disposal and recreation of the composable's [State] (for
/// example, when it scrolls out of a lazy list and back in).
///
/// [context] defaults to the composition's own [Composition.context], so a
/// composable function does not have to declare a `BuildContext context`
/// parameter itself just to call [rememberSaveable]. Pass [context]
/// explicitly only if a different one is required.
///
/// [identifier] must be unique among the [rememberSaveable] calls that share
/// a [context], since [PageStorageBucket] otherwise cannot tell them apart.
MutableStateValue<T> rememberSaveable<T>(
  T initialValue, {
  required Object identifier,
  BuildContext? context,
}) {
  final effectiveContext = context ?? ComposableRuntime.current.context;
  final bucket = PageStorage.of(effectiveContext);
  final restored = bucket.readState(effectiveContext, identifier: identifier);

  final state = remember(
    () => mutableStateOf(restored is T ? restored : initialValue),
    dispose: (value) => value.dispose(),
  );

  disposableEffect(
    effect: () {
      void listener() {
        bucket.writeState(effectiveContext, state.value, identifier: identifier);
      }

      state.addListener(listener);
      return () => state.removeListener(listener);
    },
  );

  return state;
}
