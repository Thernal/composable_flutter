// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_card.dart';

// **************************************************************************
// Generator: GeneratorPipeline<ComposableConfig>
// **************************************************************************

class SectionCard extends StatefulWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;

  final String subtitle;

  final Widget child;

  @override
  State<SectionCard> createState() {
    return _SectionCardState();
  }
}

class _SectionCardState extends State<SectionCard> {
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
    return _composition.compose(
      () => sectionCard(
        context,
        key: widget.key,
        title: widget.title,
        subtitle: widget.subtitle,
        child: widget.child,
      ),
      context: context,
    );
  }

  @override
  void dispose() {
    _composition.dispose();
    super.dispose();
  }
}
