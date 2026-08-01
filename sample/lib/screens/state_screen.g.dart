// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'state_screen.dart';

// **************************************************************************
// Generator: GeneratorPipeline<ComposableConfig>
// **************************************************************************

class StateScreen extends StatefulWidget {
  const StateScreen({super.key});

  @override
  State<StateScreen> createState() {
    return _StateScreenState();
  }
}

class _StateScreenState extends State<StateScreen> {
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
    return _composition.compose(() => stateScreen(context), context: context);
  }

  @override
  void dispose() {
    _composition.dispose();
    super.dispose();
  }
}
