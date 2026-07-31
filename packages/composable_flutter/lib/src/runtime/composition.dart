import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'composable_runtime.dart';
import 'dependency_tracking.dart';
import 'effects.dart';
import 'remembered_value.dart';
import 'state_value.dart';

/// Owns remembered values and effects for one generated widget instance.
final class Composition {
  Composition({required this.invalidate})
    : _dependencySubscription = DependencySubscription(invalidate);

  final VoidCallback invalidate;
  final DependencySubscription _dependencySubscription;

  final List<_CompositionSlot> _slots = [];
  final List<VoidCallback> _pendingCommits = [];
  int _cursor = 0;
  bool _isBuilding = false;
  bool _commitScheduled = false;
  bool _disposed = false;

  T compose<T>(T Function() body) {
    _ensureActive();
    if (_isBuilding) {
      throw StateError('A Composition cannot compose itself recursively.');
    }

    _isBuilding = true;
    _cursor = 0;

    try {
      return DependencyTracker.capture(
        _dependencySubscription,
        () => ComposableRuntime.run(composition: this, body: body),
      );
    } finally {
      _isBuilding = false;
      _removeUnusedSlots();
      _scheduleCommit();
    }
  }

  T remember<T>(
    T Function() factory, {
    List<Object?> keys = const [],
    void Function(T value)? dispose,
  }) {
    final index = _nextSlotIndex();

    if (index == _slots.length) {
      final slot = _RememberSlot<T>(
        value: factory(),
        keys: List.of(keys),
        disposer: dispose,
      );
      _slots.add(slot);
      return slot.value;
    }

    final existing = _slotAt<_RememberSlot<T>>(index, 'remember');
    if (_keysEqual(existing.keys, keys)) {
      return existing.value;
    }

    existing.dispose();
    final replacement = _RememberSlot<T>(
      value: factory(),
      keys: List.of(keys),
      disposer: dispose,
    );
    _slots[index] = replacement;
    return replacement.value;
  }

  MutableStateValue<T> rememberState<T>(T initialValue) {
    return remember(
      () => mutableStateOf(initialValue),
      dispose: (state) => state.dispose(),
    );
  }

  DerivedStateValue<T> rememberDerivedState<T>(
    T Function() calculation, {
    List<Object?> keys = const [],
    Iterable<Listenable> dependencies = const [],
    StateEquality<T>? equals,
  }) {
    return remember(
      () => derivedStateOf(
        calculation,
        dependencies: dependencies,
        equals: equals,
      ),
      keys: keys,
      dispose: (state) => state.dispose(),
    );
  }

  RememberedValue<T> rememberUpdatedValue<T>(T value) {
    final holder = remember(() => RememberedValue(value));
    holder.value = value;
    return holder;
  }

  void disposableEffect({
    List<Object?> keys = const [],
    required DisposeCallback Function() effect,
  }) {
    final index = _nextSlotIndex();

    if (index == _slots.length) {
      final slot = _DisposableEffectSlot(keys: List.of(keys), effect: effect);
      _slots.add(slot);
      _pendingCommits.add(slot.commit);
      return;
    }

    final existing = _slotAt<_DisposableEffectSlot>(index, 'disposableEffect');
    if (_keysEqual(existing.keys, keys)) {
      existing.effect = effect;
      return;
    }

    _pendingCommits.add(existing.dispose);
    final replacement = _DisposableEffectSlot(
      keys: List.of(keys),
      effect: effect,
    );
    _slots[index] = replacement;
    _pendingCommits.add(replacement.commit);
  }

  void launchedEffect({
    List<Object?> keys = const [],
    required Future<void> Function(EffectScope scope) effect,
  }) {
    disposableEffect(
      keys: keys,
      effect: () {
        final scope = EffectScope();
        unawaited(
          Future.sync(() => effect(scope)).catchError((
            Object error,
            StackTrace stack,
          ) {
            FlutterError.reportError(
              FlutterErrorDetails(
                exception: error,
                stack: stack,
                library: 'composable_flutter',
                context: ErrorDescription('while running a launchedEffect'),
              ),
            );
          }),
        );
        return scope.dispose;
      },
    );
  }

  void sideEffect(VoidCallback effect) {
    final index = _nextSlotIndex();

    if (index == _slots.length) {
      _slots.add(_SideEffectSlot());
    } else {
      _slotAt<_SideEffectSlot>(index, 'sideEffect');
    }

    _pendingCommits.add(effect);
  }

  /// Runs effects queued by the most recently completed composition.
  void commit() {
    if (_disposed || _pendingCommits.isEmpty) return;

    final callbacks = List<VoidCallback>.of(_pendingCommits);
    _pendingCommits.clear();
    for (final callback in callbacks) {
      callback();
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _pendingCommits.clear();
    _dependencySubscription.dispose();

    for (final slot in _slots.reversed) {
      slot.dispose();
    }
    _slots.clear();
  }

  int _nextSlotIndex() {
    _ensureActive();
    if (!_isBuilding) {
      throw StateError('Remember and effect APIs must run during composition.');
    }
    return _cursor++;
  }

  S _slotAt<S extends _CompositionSlot>(int index, String operation) {
    final slot = _slots[index];
    if (slot is! S) {
      throw StateError(
        'Composition slot $index changed type while calling $operation. '
        'Keep remember and effect calls in a stable order.',
      );
    }
    return slot;
  }

  void _removeUnusedSlots() {
    while (_slots.length > _cursor) {
      final slot = _slots.removeLast();
      if (slot is _DisposableEffectSlot) {
        _pendingCommits.add(slot.dispose);
      } else {
        slot.dispose();
      }
    }
  }

  void _scheduleCommit() {
    if (_pendingCommits.isEmpty || _commitScheduled || _disposed) return;
    _commitScheduled = true;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      _commitScheduled = false;
      commit();
    });
  }

  void _ensureActive() {
    if (_disposed) {
      throw StateError('This Composition has already been disposed.');
    }
  }
}

bool _keysEqual(List<Object?> left, List<Object?> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) return false;
  }
  return true;
}

sealed class _CompositionSlot {
  void dispose();
}

final class _RememberSlot<T> extends _CompositionSlot {
  _RememberSlot({
    required this.value,
    required this.keys,
    required this.disposer,
  });

  final T value;
  final List<Object?> keys;
  final void Function(T value)? disposer;

  @override
  void dispose() => disposer?.call(value);
}

final class _DisposableEffectSlot extends _CompositionSlot {
  _DisposableEffectSlot({required this.keys, required this.effect});

  final List<Object?> keys;
  DisposeCallback Function() effect;
  DisposeCallback? _cleanup;

  void commit() {
    _cleanup = effect();
  }

  @override
  void dispose() {
    _cleanup?.call();
    _cleanup = null;
  }
}

final class _SideEffectSlot extends _CompositionSlot {
  @override
  void dispose() {}
}
