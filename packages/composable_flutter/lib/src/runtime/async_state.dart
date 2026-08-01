/// Represents the state of an asynchronous computation such as a [Future].
sealed class AsyncState<T> {
  const AsyncState();

  const factory AsyncState.loading() = AsyncLoading<T>;

  const factory AsyncState.data(T value) = AsyncData<T>;

  const factory AsyncState.error(Object error, [StackTrace? stackTrace]) =
      AsyncError<T>;
}

final class AsyncLoading<T> extends AsyncState<T> {
  const AsyncLoading();

  @override
  bool operator ==(Object other) => other is AsyncLoading<T>;

  @override
  int get hashCode => (AsyncLoading<T>).hashCode;
}

final class AsyncData<T> extends AsyncState<T> {
  const AsyncData(this.value);

  final T value;

  @override
  bool operator ==(Object other) =>
      other is AsyncData<T> && other.value == value;

  @override
  int get hashCode => Object.hash(AsyncData<T>, value);
}

final class AsyncError<T> extends AsyncState<T> {
  const AsyncError(this.error, [this.stackTrace]);

  final Object error;
  final StackTrace? stackTrace;

  @override
  bool operator ==(Object other) =>
      other is AsyncError<T> && other.error == error;

  @override
  int get hashCode => Object.hash(AsyncError<T>, error);
}
