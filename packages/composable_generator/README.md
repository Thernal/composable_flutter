# composable_generator

Code-generation infrastructure for `composable_flutter`.

The generator follows a strict three-stage pipeline:

1. `AnnotationCollector` reads analyzer-backed source metadata, validates it,
   and creates immutable `GenerationConfig` objects.
2. `CodeFactory` receives only those configs and creates `code_builder` specs.
3. `CodeEmitter` converts the specs into Dart source.

`GeneratorPipeline` connects the stages to `source_gen`.

- `lib/src/core`: shared generator contracts and pipeline infrastructure.
- `lib/src/builders`: feature-specific collectors, configs, and factories.
