import 'async_state.dart';
import 'effects.dart';
import 'remember.dart';
import 'state_value.dart';

/// Runs [future] as a [launchedEffect] and exposes its progress as
/// [AsyncState]. The future restarts when [keys] change; the previous
/// state is discarded and replaced with [AsyncLoading].
StateValue<AsyncState<T>> rememberFuture<T>(
  Future<T> Function() future, {
  List<Object?> keys = const [],
}) {
  final state = remember(
    () => mutableStateOf<AsyncState<T>>(const AsyncState.loading()),
    keys: keys,
    dispose: (value) => value.dispose(),
  );

  launchedEffect(
    keys: keys,
    effect: (scope) async {
      state.value = const AsyncState.loading();
      try {
        final value = await future();
        if (scope.isActive) {
          state.value = AsyncState.data(value);
        }
      } catch (error, stackTrace) {
        if (scope.isActive) {
          state.value = AsyncState.error(error, stackTrace);
        }
      }
    },
  );

  return state;
}
