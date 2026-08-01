// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'effects_screen.dart';

// **************************************************************************
// Generator: GeneratorPipeline<ComposableConfig>
// **************************************************************************

class EffectsScreen extends StatefulWidget {
  const EffectsScreen({super.key});

  @override
  State<EffectsScreen> createState() {
    return _EffectsScreenState();
  }
}

class _EffectsScreenState extends State<EffectsScreen> {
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
    return _composition.compose(() => effectsScreen(), context: context);
  }

  @override
  void dispose() {
    _composition.dispose();
    super.dispose();
  }
}
