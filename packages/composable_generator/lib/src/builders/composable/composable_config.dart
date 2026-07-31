import '../../core/generation_config.dart';

/// Analyzer-independent description of a composable function.
final class ComposableConfig implements GenerationConfig {
  const ComposableConfig({
    required this.functionName,
    required this.className,
    required this.parameters,
  });

  final String functionName;
  final String className;
  final List<ComposableParameterConfig> parameters;
}

/// Analyzer-independent description of a composable function parameter.
final class ComposableParameterConfig {
  const ComposableParameterConfig({
    required this.name,
    required this.type,
    required this.isNamed,
    required this.isRequired,
    required this.isKey,
    this.isContext = false,
    this.defaultValueCode,
  });

  final String name;
  final String type;
  final bool isNamed;
  final bool isRequired;
  final bool isKey;
  final bool isContext;
  final String? defaultValueCode;
}
