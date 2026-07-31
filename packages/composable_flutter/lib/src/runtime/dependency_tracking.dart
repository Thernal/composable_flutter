import 'package:flutter/foundation.dart';

/// Tracks [Listenable] reads made by the currently executing calculation.
final class DependencyTracker {
  DependencyTracker._();

  static final List<Set<Listenable>> _collectorStack = [];

  static void record(Listenable dependency) {
    if (_collectorStack.isNotEmpty) {
      _collectorStack.last.add(dependency);
    }
  }

  static T capture<T>(
    DependencySubscription subscription,
    T Function() calculation, {
    Iterable<Listenable> additionalDependencies = const [],
  }) {
    final dependencies = <Listenable>{...additionalDependencies};
    _collectorStack.add(dependencies);

    try {
      return calculation();
    } finally {
      final captured = _collectorStack.removeLast();
      assert(identical(captured, dependencies));
      subscription.replaceDependencies(dependencies);
    }
  }
}

/// Maintains one observer's subscriptions to its latest dependency set.
final class DependencySubscription {
  DependencySubscription(this.onDependencyChanged);

  final VoidCallback onDependencyChanged;
  Set<Listenable> _dependencies = const {};
  bool _disposed = false;

  void replaceDependencies(Set<Listenable> nextDependencies) {
    if (_disposed) return;

    for (final dependency in _dependencies.difference(nextDependencies)) {
      dependency.removeListener(onDependencyChanged);
    }
    for (final dependency in nextDependencies.difference(_dependencies)) {
      dependency.addListener(onDependencyChanged);
    }

    _dependencies = Set.unmodifiable(nextDependencies);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;

    for (final dependency in _dependencies) {
      dependency.removeListener(onDependencyChanged);
    }
    _dependencies = const {};
  }
}
