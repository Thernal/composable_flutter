import 'package:flutter/foundation.dart';

import 'effects.dart';
import 'remember.dart';
import 'state_value.dart';

/// Subscribes to [stream] and exposes its latest event as [StateValue].
///
/// [initialValue] is used until the first event arrives. The subscription
/// restarts, and the state resets to [initialValue], whenever the identity
/// of [stream] changes or an entry in [keys] changes.
StateValue<T> collectStreamAsState<T>(
  Stream<T> stream,
  T initialValue, {
  List<Object?> keys = const [],
}) {
  final effectiveKeys = [stream, ...keys];

  final state = remember(
    () => mutableStateOf(initialValue),
    keys: effectiveKeys,
    dispose: (value) => value.dispose(),
  );

  disposableEffect(
    keys: effectiveKeys,
    effect: () {
      final subscription = stream.listen(
        (event) => state.value = event,
        onError: (Object error, StackTrace stackTrace) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'composable_flutter',
              context: ErrorDescription('while collecting a stream as state'),
            ),
          );
        },
      );
      return subscription.cancel;
    },
  );

  return state;
}
