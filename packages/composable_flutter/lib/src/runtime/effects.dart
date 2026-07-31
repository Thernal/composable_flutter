import 'package:flutter/foundation.dart';

import 'composable_runtime.dart';

typedef DisposeCallback = void Function();

void disposableEffect({
  List<Object?> keys = const [],
  required DisposeCallback Function() effect,
}) {
  ComposableRuntime.current.disposableEffect(keys: keys, effect: effect);
}

void launchedEffect({
  List<Object?> keys = const [],
  required Future<void> Function(EffectScope scope) effect,
}) {
  ComposableRuntime.current.launchedEffect(keys: keys, effect: effect);
}

void sideEffect(VoidCallback effect) {
  ComposableRuntime.current.sideEffect(effect);
}

final class EffectScope {
  bool _isActive = true;
  final List<DisposeCallback> _disposeCallbacks = [];

  bool get isActive => _isActive;

  void onDispose(DisposeCallback callback) {
    if (_isActive) {
      _disposeCallbacks.add(callback);
    } else {
      callback();
    }
  }

  void dispose() {
    if (!_isActive) return;
    _isActive = false;
    for (final callback in _disposeCallbacks.reversed) {
      callback();
    }
    _disposeCallbacks.clear();
  }
}
