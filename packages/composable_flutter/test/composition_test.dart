import 'dart:async';

import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('remember retains a value and recreates it when keys change', () {
    var creations = 0;
    var disposals = 0;
    final composition = Composition(invalidate: () {});

    int build(int key) {
      return composition.compose(
        () => remember(
          () => ++creations,
          keys: [key],
          dispose: (_) => disposals++,
        ),
      );
    }

    expect(build(1), 1);
    expect(build(1), 1);
    expect(creations, 1);
    expect(build(2), 2);
    expect(disposals, 1);

    composition.dispose();
    expect(disposals, 2);
  });

  test('rememberState retains its value and invalidates composition', () {
    var invalidations = 0;
    final composition = Composition(invalidate: () => invalidations++);

    late MutableStateValue<int> first;
    final firstValue = composition.compose(() {
      first = rememberState(0);
      return first.value;
    });
    first.value++;
    late MutableStateValue<int> second;
    final secondValue = composition.compose(() {
      second = rememberState(0);
      return second.value;
    });

    expect(firstValue, 0);
    expect(identical(first, second), isTrue);
    expect(secondValue, 1);
    expect(invalidations, 1);

    composition.dispose();
  });

  test('mutableStateOf notifies only when its value changes', () {
    final state = mutableStateOf(1);
    var notifications = 0;
    state.addListener(() => notifications++);

    state.value = 1;
    state.value = 2;

    expect(state.value, 2);
    expect(notifications, 1);
    state.dispose();
  });

  test('derivedStateOf tracks state reads and suppresses equal results', () {
    final source = mutableStateOf(0);
    final isPositive = derivedStateOf(() => source.value > 0);
    var notifications = 0;
    isPositive.addListener(() => notifications++);

    source.value = -1;
    expect(isPositive.value, isFalse);
    expect(notifications, 0);

    source.value = 1;
    expect(isPositive.value, isTrue);
    expect(notifications, 1);

    isPositive.dispose();
    source.dispose();
  });

  test('rememberDerivedState invalidates only when derived value changes', () {
    var invalidations = 0;
    final composition = Composition(invalidate: () => invalidations++);
    late MutableStateValue<int> source;

    bool build() {
      return composition.compose(() {
        source = rememberState(0);
        final isPositive = rememberDerivedState(() => source.value > 0);
        return isPositive.value;
      });
    }

    expect(build(), isFalse);
    source.value = -1;
    expect(invalidations, 0);
    source.value = 1;
    expect(invalidations, 1);
    expect(build(), isTrue);

    composition.dispose();
  });

  test('disposableEffect starts on commit and cleans up when removed', () {
    var starts = 0;
    var cleanups = 0;
    final composition = Composition(invalidate: () {});

    composition.compose(() {
      disposableEffect(
        effect: () {
          starts++;
          return () => cleanups++;
        },
      );
    });

    expect(starts, 0);
    composition.commit();
    expect(starts, 1);

    composition.compose(() {});
    composition.commit();
    expect(cleanups, 1);

    composition.dispose();
  });

  test(
    'launchedEffect scope is cancelled when it leaves composition',
    () async {
      final scopeCompleter = Completer<EffectScope>();
      final composition = Composition(invalidate: () {});

      composition.compose(() {
        launchedEffect(
          effect: (scope) async {
            scopeCompleter.complete(scope);
          },
        );
      });
      composition.commit();

      final scope = await scopeCompleter.future;
      expect(scope.isActive, isTrue);

      composition.compose(() {});
      composition.commit();
      expect(scope.isActive, isFalse);

      composition.dispose();
    },
  );

  test('sideEffect runs after each committed composition', () {
    var calls = 0;
    final composition = Composition(invalidate: () {});

    for (var index = 0; index < 2; index++) {
      composition.compose(() => sideEffect(() => calls++));
      expect(calls, index);
      composition.commit();
    }

    expect(calls, 2);
    composition.dispose();
  });

  test('remember, rememberState and effects throw outside a composition', () {
    expect(() => remember(() => 1), throwsStateError);
    expect(() => rememberState(0), throwsStateError);
    expect(
      () => disposableEffect(effect: () => () {}),
      throwsStateError,
    );
  });

  test('composition throws when a slot changes kind across builds', () {
    final composition = Composition(invalidate: () {});

    composition.compose(() => remember(() => 1));

    expect(
      () => composition.compose(
        () => disposableEffect(effect: () => () {}),
      ),
      throwsStateError,
    );

    composition.dispose();
  });

  test(
    'a slot-kind change is tolerated once right after markReassembled',
    () {
      final composition = Composition(invalidate: () {});
      var cleanups = 0;

      composition.compose(
        () => remember(() => 1, dispose: (_) => cleanups++),
      );

      composition.markReassembled();
      var effectRan = false;
      composition.compose(() {
        disposableEffect(
          effect: () {
            effectRan = true;
            return () {};
          },
        );
      });
      composition.commit();

      expect(effectRan, isTrue);
      expect(cleanups, 1);

      // The tolerance only covers the build right after markReassembled.
      expect(
        () => composition.compose(() => remember(() => 3)),
        throwsStateError,
      );

      composition.dispose();
    },
  );

  test('remember treats repeated NaN keys as unchanged', () {
    final composition = Composition(invalidate: () {});
    var creations = 0;

    int build() {
      return composition.compose(
        () => remember(() => ++creations, keys: [double.nan]),
      );
    }

    expect(build(), 1);
    expect(build(), 1);
    expect(creations, 1);

    composition.dispose();
  });

  test('remember treats 0.0 and -0.0 keys as different', () {
    final composition = Composition(invalidate: () {});
    var creations = 0;

    int build(double key) {
      return composition.compose(
        () => remember(() => ++creations, keys: [key]),
      );
    }

    expect(build(0.0), 1);
    expect(build(-0.0), 2);

    composition.dispose();
  });

  test('composition throws once disposed', () {
    final composition = Composition(invalidate: () {});
    composition.compose(() {});
    composition.dispose();

    expect(() => composition.compose(() {}), throwsStateError);
  });

  test('composition throws when composed recursively', () {
    final composition = Composition(invalidate: () {});

    expect(
      () => composition.compose(() => composition.compose(() {})),
      throwsStateError,
    );

    composition.dispose();
  });

  test('launchedEffect reports uncaught errors via FlutterError', () async {
    final composition = Composition(invalidate: () {});
    final originalHandler = FlutterError.onError;
    FlutterErrorDetails? reported;
    FlutterError.onError = (details) => reported = details;

    try {
      composition.compose(() {
        launchedEffect(effect: (scope) async => throw StateError('boom'));
      });
      composition.commit();

      await Future<void>.delayed(Duration.zero);

      expect(reported, isNotNull);
      expect(reported!.library, 'composable_flutter');
      expect(reported!.exception, isA<StateError>());
    } finally {
      FlutterError.onError = originalHandler;
      composition.dispose();
    }
  });
}
