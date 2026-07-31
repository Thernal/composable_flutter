import 'package:code_builder/code_builder.dart';

import 'generation_config.dart';

/// Creates code models using config data only.
///
/// Factories deliberately receive no analyzer element, [LibraryReader], or
/// [BuildStep]. Everything required for generation must exist in [C].
abstract interface class CodeFactory<C extends GenerationConfig> {
  Iterable<Spec> create(C config);
}
