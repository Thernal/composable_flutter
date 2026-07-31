import 'dart:async';

import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import 'annotation_collector.dart';
import 'code_emitter.dart';
import 'code_factory.dart';
import 'generation_config.dart';

/// Adapts the three-stage generation pipeline to `source_gen`.
///
/// The stages are:
/// 1. [AnnotationCollector] extracts and validates config data.
/// 2. [CodeFactory] creates code models using only those configs.
/// 3. [CodeEmitter] serializes the models into Dart source.
final class GeneratorPipeline<C extends GenerationConfig> extends Generator {
  GeneratorPipeline({
    required this.collector,
    required this.factory,
    CodeEmitter? emitter,
  }) : emitter = emitter ?? DartCodeEmitter();

  final AnnotationCollector<C> collector;
  final CodeFactory<C> factory;
  final CodeEmitter emitter;

  @override
  FutureOr<String> generate(LibraryReader library, BuildStep buildStep) async {
    final configs = await collector.collect(library, buildStep);
    final specs = configs.expand(factory.create);

    return emitter.emit(specs);
  }
}
