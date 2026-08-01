import 'package:code_builder/code_builder.dart';
import 'package:composable_generator/composable_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('factory output can be emitted as Dart source', () {
    final config = _TestConfig('GeneratedComposable');
    final specs = _TestFactory().create(config);

    final source = DartCodeEmitter().emit(specs);

    expect(source, contains('class GeneratedComposable'));
  });

  test('composable parameters become fields and invocation arguments', () {
    const config = ComposableConfig(
      functionName: 'dsAppBar',
      className: 'DsAppBar',
      parameters: [
        ComposableParameterConfig(
          name: 'key',
          type: 'Key?',
          isNamed: true,
          isRequired: false,
          isKey: true,
        ),
        ComposableParameterConfig(
          name: 'title',
          type: 'String',
          isNamed: true,
          isRequired: true,
          isKey: false,
        ),
      ],
    );

    final source = DartCodeEmitter().emit(ComposableFactory().create(config));

    expect(source, contains('const DsAppBar({'));
    expect(source, contains('super.key'));
    expect(source, contains('required this.title'));
    expect(source, contains('final String title'));
    expect(source, isNot(contains('final Key? key')));
    expect(source, contains('extends StatefulWidget'));
    expect(source, contains('late final Composition _composition'));
    expect(source, contains('dsAppBar(key: widget.key, title: widget.title)'));
    expect(
      source,
      contains(
        'compose(() => dsAppBar(key: widget.key, title: widget.title), '
        'context: context)',
      ),
    );
    expect(source, contains('void reassemble()'));
    expect(source, contains('_composition.markReassembled()'));
  });
}

final class _TestConfig implements GenerationConfig {
  const _TestConfig(this.name);

  final String name;
}

final class _TestFactory implements CodeFactory<_TestConfig> {
  @override
  Iterable<Spec> create(_TestConfig config) {
    return [Class((builder) => builder.name = config.name)];
  }
}
