import 'composition.dart';

/// Provides the composition currently executing on this isolate.
final class ComposableRuntime {
  ComposableRuntime._();

  static final List<Composition> _stack = [];

  static Composition get current {
    if (_stack.isEmpty) {
      throw StateError(
        'Composable runtime APIs can only be called while a generated '
        'composable widget is building.',
      );
    }

    return _stack.last;
  }

  static T run<T>({
    required Composition composition,
    required T Function() body,
  }) {
    _stack.add(composition);

    try {
      return body();
    } finally {
      final removed = _stack.removeLast();
      assert(identical(removed, composition), 'Composition stack corrupted.');
    }
  }
}
