import 'package:composable_annotation/composable_annotation.dart';
import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter/material.dart';

import '../widgets/section_card.dart';

part 'state_screen.g.dart';

@composable
Widget stateScreen(BuildContext context) {
  final count = rememberState(0);
  final step = rememberState(1);
  final controlsEnabled = rememberState(true);

  return ListView(
    key: const PageStorageKey('state-screen'),
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'State',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text('Notifier-backed values retained across generated rebuilds.'),
      const SizedBox(height: 20),
      SectionCard(
        title: 'rememberState',
        subtitle: 'Changing value invalidates only this composable boundary.',
        child: Row(
          children: [
            IconButton.filledTonal(
              onPressed: controlsEnabled.value
                  ? () => count.value -= step.value
                  : null,
              icon: const Icon(Icons.remove),
            ),
            Expanded(
              child: Text(
                '${count.value}',
                key: const ValueKey('count-value'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium,
              ),
            ),
            IconButton.filled(
              onPressed: controlsEnabled.value
                  ? () => count.value += step.value
                  : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: 'Multiple remembered values',
        subtitle: 'Every call owns a stable composition slot.',
        child: Column(
          children: [
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('Step 1')),
                ButtonSegment(value: 5, label: Text('Step 5')),
                ButtonSegment(value: 10, label: Text('Step 10')),
              ],
              selected: {step.value},
              onSelectionChanged: (value) => step.value = value.first,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Controls enabled'),
              value: controlsEnabled.value,
              onChanged: (value) => controlsEnabled.value = value,
            ),
          ],
        ),
      ),
    ],
  );
}
