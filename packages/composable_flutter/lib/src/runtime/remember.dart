import 'package:flutter/foundation.dart';

import 'composable_runtime.dart';
import 'remembered_value.dart';
import 'state_value.dart';

T remember<T>(
  T Function() factory, {
  List<Object?> keys = const [],
  void Function(T value)? dispose,
}) {
  return ComposableRuntime.current.remember(
    factory,
    keys: keys,
    dispose: dispose,
  );
}

MutableStateValue<T> rememberState<T>(T initialValue) {
  return ComposableRuntime.current.rememberState(initialValue);
}

DerivedStateValue<T> rememberDerivedState<T>(
  T Function() calculation, {
  List<Object?> keys = const [],
  Iterable<Listenable> dependencies = const [],
  StateEquality<T>? equals,
}) {
  return ComposableRuntime.current.rememberDerivedState(
    calculation,
    keys: keys,
    dependencies: dependencies,
    equals: equals,
  );
}

RememberedValue<T> rememberUpdatedValue<T>(T value) {
  return ComposableRuntime.current.rememberUpdatedValue(value);
}
