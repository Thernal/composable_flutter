import 'package:composable_annotation/composable_annotation.dart';
import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../widgets/section_card.dart';

part 'custom_patterns_screen.g.dart';

@composable
Widget customPatternsScreen() {
  final query = rememberState('');
  final controller = rememberTextEditingController();
  final debouncedQuery = rememberDebouncedValue(
    query.value,
    const Duration(milliseconds: 350),
  );
  final filteredItems = rememberDerivedState(
    () => _items
        .where(
          (item) =>
              item.toLowerCase().contains(debouncedQuery.value.toLowerCase()),
        )
        .toList(growable: false),
    equals: listEquals,
  );

  return ListView(
    key: const PageStorageKey('patterns-screen'),
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'Custom patterns',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text('Build domain-specific helpers from runtime primitives.'),
      const SizedBox(height: 20),
      SectionCard(
        title: 'rememberDebouncedValue',
        subtitle: debouncedQuery.value.isEmpty
            ? 'Type to filter'
            : 'Settled value: “${debouncedQuery.value}”',
        child: TextField(
          key: const ValueKey('pattern-search-field'),
          controller: controller,
          onChanged: (value) => query.value = value,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.search),
            hintText: 'Search patterns',
          ),
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: 'rememberDerivedState',
        subtitle: '${filteredItems.value.length} result(s)',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in filteredItems.value) Chip(label: Text(item)),
            if (filteredItems.value.isEmpty) const Text('No matching pattern'),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const SectionCard(
        title: 'Helper implementation',
        subtitle: 'No generator-specific implementation is required.',
        child: SelectableText('''
final result = rememberState(value);
launchedEffect(
  keys: [value],
  effect: (scope) async { /* debounce */ },
);'''),
      ),
    ],
  );
}

MutableStateValue<String> rememberDebouncedValue(
  String value,
  Duration duration,
) {
  final result = rememberState(value);

  launchedEffect(
    keys: [value, duration],
    effect: (scope) async {
      await Future<void>.delayed(duration);
      if (scope.isActive) {
        result.value = value;
      }
    },
  );

  return result;
}

const _items = [
  'rememberTextEditingController',
  'rememberFocusNode',
  'rememberScrollController',
  'rememberDebouncedValue',
  'mutableStateOf',
  'derivedStateOf',
  'collectStreamAsState',
  'observeLifecycle',
];
