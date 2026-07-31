import 'package:composable_annotation/composable_annotation.dart';
import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter/material.dart';

import '../widgets/section_card.dart';

part 'controllers_screen.g.dart';

@composable
Widget controllersScreen() {
  final textController = rememberTextEditingController(
    initialText: 'Remembered text',
  );
  final focusNode = rememberFocusNode();
  final scrollController = rememberScrollController();
  final isFocused = rememberState(false);

  disposableEffect(
    keys: [focusNode],
    effect: () {
      void listener() => isFocused.value = focusNode.hasFocus;
      focusNode.addListener(listener);
      return () => focusNode.removeListener(listener);
    },
  );

  return ListView(
    key: const PageStorageKey('controllers-screen'),
    controller: scrollController,
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'Controllers',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text('Reusable rememberX helpers own and dispose resources.'),
      const SizedBox(height: 20),
      SectionCard(
        title: 'rememberTextEditingController',
        subtitle: isFocused.value
            ? 'DisposableEffect reports: focused'
            : 'DisposableEffect reports: idle',
        child: TextField(
          key: const ValueKey('controller-field'),
          controller: textController,
          focusNode: focusNode,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.edit),
          ),
        ),
      ),
      const SizedBox(height: 16),
      const SectionCard(
        title: 'Custom helper pattern',
        subtitle: 'This helper is ordinary Dart built on top of remember.',
        child: SelectableText('''
TextEditingController rememberTextEditingController() {
  return remember(
    TextEditingController.new,
    dispose: (value) => value.dispose(),
  );
}'''),
      ),
    ],
  );
}
