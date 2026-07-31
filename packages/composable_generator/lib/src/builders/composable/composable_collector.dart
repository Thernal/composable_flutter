import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:composable_annotation/composable_annotation.dart';
import 'package:source_gen/source_gen.dart';

import '../../core/annotation_collector.dart';
import 'composable_config.dart';

final class ComposableCollector
    implements AnnotationCollector<ComposableConfig> {
  static const _annotationChecker = TypeChecker.typeNamed(
    ComposableAnnotation,
    inPackage: 'composable_annotation',
  );

  @override
  Iterable<ComposableConfig> collect(
    LibraryReader library,
    BuildStep buildStep,
  ) sync* {
    for (final annotated in library.annotatedWith(_annotationChecker)) {
      final element = annotated.element;

      if (element is! TopLevelFunctionElement) {
        throw InvalidGenerationSourceError(
          '@Composable can only annotate a top-level function.',
          element: element,
        );
      }

      final returnType = element.returnType.getDisplayString();
      if (returnType != 'Widget') {
        throw InvalidGenerationSourceError(
          '@Composable functions must return Widget, but '
          '${element.displayName} returns $returnType.',
          element: element,
        );
      }

      final className = _toPascalCase(element.displayName);
      if (library.findType(className) != null) {
        throw InvalidGenerationSourceError(
          'Cannot generate $className because it is already declared.',
          element: element,
        );
      }

      yield ComposableConfig(
        functionName: element.displayName,
        className: className,
        parameters: element.formalParameters
            .map((parameter) {
              final name = parameter.displayName;
              final type = parameter.type.getDisplayString();
              final isKey = name == 'key' && type == 'Key?';
              final isContext = name == 'context' && type == 'BuildContext';

              if (name == 'key' && !isKey) {
                throw InvalidGenerationSourceError(
                  'A parameter named key must have the type Key?.',
                  element: element,
                );
              }

              if (name == 'context' && !isContext) {
                throw InvalidGenerationSourceError(
                  'A parameter named context must have the type BuildContext.',
                  element: element,
                );
              }

              if (parameter.isOptionalPositional) {
                throw InvalidGenerationSourceError(
                  'Optional positional parameters are not supported yet. '
                  'Use a named parameter instead.',
                  element: element,
                );
              }

              return ComposableParameterConfig(
                name: name,
                type: type,
                isNamed: parameter.isNamed,
                isRequired: parameter.isRequired,
                isKey: isKey,
                isContext: isContext,
                defaultValueCode: parameter.defaultValueCode,
              );
            })
            .toList(growable: false),
      );
    }
  }

  String _toPascalCase(String name) {
    return name
        .split(RegExp(r'[_\-\s]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join();
  }
}
