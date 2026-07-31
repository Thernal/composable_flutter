import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import 'src/builders/composable/composable_collector.dart';
import 'src/builders/composable/composable_config.dart';
import 'src/builders/composable/composable_factory.dart';
import 'src/core/generator_pipeline.dart';

Builder composableBuilder(BuilderOptions options) {
  return SharedPartBuilder([
    GeneratorPipeline<ComposableConfig>(
      collector: ComposableCollector(),
      factory: ComposableFactory(),
    ),
  ], 'composable');
}
