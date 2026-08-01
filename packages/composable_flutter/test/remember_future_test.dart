import 'dart:async';

import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('rememberFuture starts loading then resolves to data', () async {
    final composition = Composition(invalidate: () {});
    final completer = Completer<int>();

    late StateValue<AsyncState<int>> state;
    composition.compose(() {
      state = rememberFuture(() => completer.future);
    });
    composition.commit();

    expect(state.value, const AsyncState<int>.loading());

    completer.complete(42);
    await Future<void>.delayed(Duration.zero);

    expect(state.value, const AsyncState<int>.data(42));

    composition.dispose();
  });

  test('rememberFuture surfaces errors as AsyncError', () async {
    final composition = Composition(invalidate: () {});
    final completer = Completer<int>();

    late StateValue<AsyncState<int>> state;
    composition.compose(() {
      state = rememberFuture(() => completer.future);
    });
    composition.commit();

    completer.completeError(StateError('boom'));
    await Future<void>.delayed(Duration.zero);

    final value = state.value;
    expect(value, isA<AsyncError<int>>());
    expect((value as AsyncError<int>).error, isA<StateError>());

    composition.dispose();
  });

  test(
    'rememberFuture restarts and ignores late results from a stale key',
    () async {
      final composition = Composition(invalidate: () {});
      final completers = <Completer<int>>[];

      Future<int> buildFuture() {
        final completer = Completer<int>();
        completers.add(completer);
        return completer.future;
      }

      late StateValue<AsyncState<int>> state;
      void build(int key) {
        composition.compose(() {
          state = rememberFuture(buildFuture, keys: [key]);
        });
        composition.commit();
      }

      build(1);
      expect(completers.length, 1);
      expect(state.value, const AsyncState<int>.loading());

      build(2);
      expect(completers.length, 2);
      expect(state.value, const AsyncState<int>.loading());

      completers[0].complete(1);
      await Future<void>.delayed(Duration.zero);
      expect(state.value, const AsyncState<int>.loading());

      completers[1].complete(2);
      await Future<void>.delayed(Duration.zero);
      expect(state.value, const AsyncState<int>.data(2));

      composition.dispose();
    },
  );
}
