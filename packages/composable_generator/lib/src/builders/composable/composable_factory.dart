import 'package:code_builder/code_builder.dart';

import '../../core/code_factory.dart';
import 'composable_config.dart';

final class ComposableFactory implements CodeFactory<ComposableConfig> {
  @override
  Iterable<Spec> create(ComposableConfig config) {
    final valueParameters = config.parameters.where(
      (parameter) => !parameter.isKey && !parameter.isContext,
    );

    return [
      Class((classBuilder) {
        classBuilder
          ..name = config.className
          ..extend = refer('StatefulWidget')
          ..fields.addAll(
            valueParameters.map(
              (parameter) => Field((fieldBuilder) {
                fieldBuilder
                  ..name = parameter.name
                  ..type = refer(parameter.type)
                  ..modifier = FieldModifier.final$;
              }),
            ),
          )
          ..constructors.add(
            Constructor((constructorBuilder) {
              constructorBuilder.constant = true;

              for (final parameter in valueParameters) {
                final generatedParameter = Parameter((parameterBuilder) {
                  parameterBuilder
                    ..name = parameter.name
                    ..named = parameter.isNamed
                    ..required = parameter.isNamed && parameter.isRequired
                    ..toThis = true;

                  final defaultValueCode = parameter.defaultValueCode;
                  if (defaultValueCode != null) {
                    parameterBuilder.defaultTo = Code(defaultValueCode);
                  }
                });

                if (parameter.isNamed) {
                  constructorBuilder.optionalParameters.add(generatedParameter);
                } else {
                  constructorBuilder.requiredParameters.add(generatedParameter);
                }
              }

              constructorBuilder.optionalParameters.insert(
                0,
                Parameter((parameterBuilder) {
                  parameterBuilder
                    ..name = 'key'
                    ..named = true
                    ..toSuper = true;
                }),
              );
            }),
          )
          ..methods.add(
            Method((methodBuilder) {
              methodBuilder
                ..annotations.add(refer('override'))
                ..returns = refer('State<${config.className}>')
                ..name = 'createState'
                ..body = Code('return _${config.className}State();');
            }),
          );
      }),
      Class((classBuilder) {
        classBuilder
          ..name = '_${config.className}State'
          ..extend = refer('State<${config.className}>')
          ..fields.add(
            Field((fieldBuilder) {
              fieldBuilder
                ..name = '_composition'
                ..type = refer('Composition')
                ..modifier = FieldModifier.final$
                ..late = true;
            }),
          )
          ..methods.addAll([
            Method((methodBuilder) {
              methodBuilder
                ..annotations.add(refer('override'))
                ..returns = refer('void')
                ..name = 'initState'
                ..body = const Code('''
super.initState();
_composition = Composition(invalidate: _invalidate);
''');
            }),
            Method((methodBuilder) {
              methodBuilder
                ..returns = refer('void')
                ..name = '_invalidate'
                ..body = const Code('''
if (mounted) {
  setState(() {});
}
''');
            }),
            Method((methodBuilder) {
              methodBuilder
                ..annotations.add(refer('override'))
                ..returns = refer('void')
                ..name = 'reassemble'
                ..body = const Code('''
super.reassemble();
_composition.markReassembled();
''');
            }),
            Method((methodBuilder) {
              methodBuilder
                ..annotations.add(refer('override'))
                ..returns = refer('Widget')
                ..name = 'build'
                ..requiredParameters.add(
                  Parameter((parameterBuilder) {
                    parameterBuilder
                      ..name = 'context'
                      ..type = refer('BuildContext');
                  }),
                )
                ..body = Code(
                  'return _composition.compose(() => ${config.functionName}('
                  '${_buildInvocationArguments(config.parameters, useWidget: true)}'
                  '), context: context);',
                );
            }),
            Method((methodBuilder) {
              methodBuilder
                ..annotations.add(refer('override'))
                ..returns = refer('void')
                ..name = 'dispose'
                ..body = const Code('''
_composition.dispose();
super.dispose();
''');
            }),
          ]);
      }),
    ];
  }

  String _buildInvocationArguments(
    List<ComposableParameterConfig> parameters, {
    bool useWidget = false,
  }) {
    return parameters
        .map((parameter) {
          final value = parameter.isContext
              ? 'context'
              : useWidget
              ? 'widget.${parameter.name}'
              : parameter.name;
          if (parameter.isNamed) {
            return '${parameter.name}: $value';
          }
          return value;
        })
        .join(', ');
  }
}
