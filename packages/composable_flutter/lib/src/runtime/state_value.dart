import 'package:flutter/foundation.dart';

import 'dependency_tracking.dart';

typedef StateEquality<T> = bool Function(T previous, T next);

/// Read-only observable state whose reads participate in dependency tracking.
abstract interface class StateValue<T> implements ValueListenable<T> {
  @override
  T get value;

  void dispose();
}

/// Mutable counterpart of [StateValue].
abstract interface class MutableStateValue<T> implements StateValue<T> {
  @override
  T get value;

  set value(T value);
}

/// Read-only state calculated from one or more other observable states.
abstract interface class DerivedStateValue<T> implements StateValue<T> {}

MutableStateValue<T> mutableStateOf<T>(T initialValue) {
  return _MutableStateValue<T>(initialValue);
}

DerivedStateValue<T> derivedStateOf<T>(
  T Function() calculation, {
  Iterable<Listenable> dependencies = const [],
  StateEquality<T>? equals,
}) {
  return _DerivedStateValue<T>(
    calculation: calculation,
    dependencies: dependencies,
    equals: equals ?? _defaultEquals,
  );
}

bool _defaultEquals<T>(T previous, T next) => previous == next;

final class _MutableStateValue<T> extends ChangeNotifier
    implements MutableStateValue<T> {
  _MutableStateValue(this._value);

  T _value;

  @override
  T get value {
    DependencyTracker.record(this);
    return _value;
  }

  @override
  set value(T value) {
    if (_value == value) return;
    _value = value;
    notifyListeners();
  }
}

final class _DerivedStateValue<T> extends ChangeNotifier
    implements DerivedStateValue<T> {
  _DerivedStateValue({
    required this._calculation,
    required Iterable<Listenable> dependencies,
    required this._equals,
  }) : _explicitDependencies = List.unmodifiable(dependencies) {
    _subscription = DependencySubscription(_onDependencyChanged);
    _value = _evaluate();
  }

  final T Function() _calculation;
  final List<Listenable> _explicitDependencies;
  final StateEquality<T> _equals;
  late final DependencySubscription _subscription;
  late T _value;
  bool _isCalculating = false;

  @override
  T get value {
    DependencyTracker.record(this);
    return _value;
  }

  T _evaluate() {
    if (_isCalculating) {
      throw StateError('A derived state calculation cannot read itself.');
    }

    _isCalculating = true;
    try {
      return DependencyTracker.capture(
        _subscription,
        _calculation,
        additionalDependencies: _explicitDependencies,
      );
    } finally {
      _isCalculating = false;
    }
  }

  void _onDependencyChanged() {
    final next = _evaluate();
    if (_equals(_value, next)) return;

    _value = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.dispose();
    super.dispose();
  }
}
