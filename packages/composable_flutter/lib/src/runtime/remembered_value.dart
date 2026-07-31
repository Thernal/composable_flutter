/// A non-observable holder that always exposes the latest supplied value.
final class RememberedValue<T> {
  RememberedValue(this.value);

  T value;
}
