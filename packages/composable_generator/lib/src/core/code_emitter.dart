import 'package:code_builder/code_builder.dart';

/// Turns code models into Dart source.
abstract interface class CodeEmitter {
  String emit(Iterable<Spec> specs);
}

/// Default [CodeEmitter] backed by `package:code_builder`.
final class DartCodeEmitter implements CodeEmitter {
  DartCodeEmitter({DartEmitter? emitter})
    : _emitter = emitter ?? DartEmitter(useNullSafetySyntax: true);

  final DartEmitter _emitter;

  @override
  String emit(Iterable<Spec> specs) {
    return specs.map((spec) => '${spec.accept(_emitter)}').join('\n\n');
  }
}
