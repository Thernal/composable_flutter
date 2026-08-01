import 'dart:async';

import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('collectStreamAsState exposes the latest stream event', () async {
    final composition = Composition(invalidate: () {});
    final controller = StreamController<int>();

    late StateValue<int> state;
    composition.compose(() {
      state = collectStreamAsState(controller.stream, 0);
    });
    composition.commit();

    expect(state.value, 0);

    controller.add(1);
    await Future<void>.delayed(Duration.zero);
    expect(state.value, 1);

    composition.dispose();
    await controller.close();
  });

  test('collectStreamAsState cancels its subscription on dispose', () async {
    final composition = Composition(invalidate: () {});
    final controller = StreamController<int>();

    composition.compose(() {
      collectStreamAsState(controller.stream, 0);
    });
    composition.commit();

    expect(controller.hasListener, isTrue);
    composition.dispose();
    expect(controller.hasListener, isFalse);

    await controller.close();
  });

  test(
    'collectStreamAsState restarts and resets to initialValue when the '
    'stream identity changes',
    () async {
      final composition = Composition(invalidate: () {});
      final firstController = StreamController<int>();
      final secondController = StreamController<int>();

      late StateValue<int> state;
      void build(Stream<int> stream) {
        composition.compose(() {
          state = collectStreamAsState(stream, -1);
        });
        composition.commit();
      }

      build(firstController.stream);
      firstController.add(10);
      await Future<void>.delayed(Duration.zero);
      expect(state.value, 10);

      build(secondController.stream);
      expect(state.value, -1);
      expect(firstController.hasListener, isFalse);

      secondController.add(20);
      await Future<void>.delayed(Duration.zero);
      expect(state.value, 20);

      composition.dispose();
      await firstController.close();
      await secondController.close();
    },
  );
}
