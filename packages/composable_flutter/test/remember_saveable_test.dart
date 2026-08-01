import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rememberSaveable restores its value from the page storage '
      'bucket after the composition is recreated', (tester) async {
    final bucket = PageStorageBucket();
    late BuildContext context;

    await tester.pumpWidget(
      MaterialApp(
        home: PageStorage(
          bucket: bucket,
          child: Builder(
            builder: (builderContext) {
              context = builderContext;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    final firstComposition = Composition(invalidate: () {});
    late MutableStateValue<int> firstState;
    firstComposition.compose(() {
      firstState = rememberSaveable(0, identifier: 'counter');
    }, context: context);
    firstComposition.commit();

    expect(firstState.value, 0);
    firstState.value = 42;
    firstComposition.dispose();

    final secondComposition = Composition(invalidate: () {});
    late MutableStateValue<int> secondState;
    secondComposition.compose(() {
      secondState = rememberSaveable(0, identifier: 'counter');
    }, context: context);

    expect(secondState.value, 42);

    secondComposition.dispose();
  });

  testWidgets('rememberSaveable keeps calls with different identifiers '
      'independent', (tester) async {
    final bucket = PageStorageBucket();
    late BuildContext context;

    await tester.pumpWidget(
      MaterialApp(
        home: PageStorage(
          bucket: bucket,
          child: Builder(
            builder: (builderContext) {
              context = builderContext;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    final composition = Composition(invalidate: () {});
    late MutableStateValue<int> first;
    late MutableStateValue<String> second;
    composition.compose(() {
      first = rememberSaveable(0, identifier: 'first');
      second = rememberSaveable('idle', identifier: 'second');
    }, context: context);
    composition.commit();

    first.value = 7;
    second.value = 'running';

    expect(bucket.readState(context, identifier: 'first'), 7);
    expect(bucket.readState(context, identifier: 'second'), 'running');

    composition.dispose();
  });

  testWidgets('rememberSaveable accepts an explicit context override', (
    tester,
  ) async {
    final ambientBucket = PageStorageBucket();
    final explicitBucket = PageStorageBucket();
    late BuildContext ambientContext;
    late BuildContext explicitContext;

    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            PageStorage(
              bucket: ambientBucket,
              child: Builder(
                builder: (context) {
                  ambientContext = context;
                  return const SizedBox();
                },
              ),
            ),
            PageStorage(
              bucket: explicitBucket,
              child: Builder(
                builder: (context) {
                  explicitContext = context;
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );

    final composition = Composition(invalidate: () {});
    late MutableStateValue<int> state;
    composition.compose(() {
      state = rememberSaveable(
        0,
        identifier: 'counter',
        context: explicitContext,
      );
    }, context: ambientContext);
    composition.commit();

    state.value = 5;

    expect(ambientBucket.readState(ambientContext, identifier: 'counter'), isNull);
    expect(explicitBucket.readState(explicitContext, identifier: 'counter'), 5);

    composition.dispose();
  });

  test(
    'rememberSaveable throws when no context is available anywhere',
    () {
      final composition = Composition(invalidate: () {});

      expect(
        () => composition.compose(() {
          rememberSaveable(0, identifier: 'counter');
        }),
        throwsStateError,
      );

      composition.dispose();
    },
  );
}
