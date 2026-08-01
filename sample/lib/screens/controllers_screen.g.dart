// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'controllers_screen.dart';

// **************************************************************************
// Generator: GeneratorPipeline<ComposableConfig>
// **************************************************************************

class ControllersScreen extends StatefulWidget {
  const ControllersScreen({super.key});

  @override
  State<ControllersScreen> createState() {
    return _ControllersScreenState();
  }
}

class _ControllersScreenState extends State<ControllersScreen> {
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
    return _composition.compose(() => controllersScreen(), context: context);
  }

  @override
  void dispose() {
    _composition.dispose();
    super.dispose();
  }
}
