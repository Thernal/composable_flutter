import 'dart:async';

import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import 'generation_config.dart';

/// Reads source metadata and converts it into generation configs.
///
/// This is the only pipeline stage that should depend on analyzer-backed
/// source information. Validation related to the annotated declarations also
/// belongs here.
abstract interface class AnnotationCollector<C extends GenerationConfig> {
  FutureOr<Iterable<C>> collect(LibraryReader library, BuildStep buildStep);
}
