// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_patterns_screen.dart';

// **************************************************************************
// Generator: GeneratorPipeline<ComposableConfig>
// **************************************************************************

class CustomPatternsScreen extends StatefulWidget {
  const CustomPatternsScreen({super.key});

  @override
  State<CustomPatternsScreen> createState() {
    return _CustomPatternsScreenState();
  }
}

class _CustomPatternsScreenState extends State<CustomPatternsScreen> {
  late final Composition _composition;

  @override
  void initState() {
    super.initState();
    _composition = Composition(invalidate: _invalidate);
  }

  void _invalidate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    _composition.markReassembled();
  }

  @override
  Widget build(BuildContext context) {
    return _composition.compose(() => customPatternsScreen(), context: context);
  }

  @override
  void dispose() {
    _composition.dispose();
    super.dispose();
  }
}
