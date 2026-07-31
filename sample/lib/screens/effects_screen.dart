import 'dart:async';

import 'package:composable_annotation/composable_annotation.dart';
import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter/material.dart';

import '../widgets/section_card.dart';

part 'effects_screen.g.dart';

@composable
Widget effectsScreen() {
  final effectKey = rememberState(0);
  final ticks = rememberState(0);
  final launchStatus = rememberState('Waiting');
  final latestKey = rememberUpdatedValue(effectKey.value);

  disposableEffect(
    effect: () {
      final timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => ticks.value++,
      );
      return timer.cancel;
    },
  );

  launchedEffect(
    keys: [effectKey.value],
    effect: (scope) async {
      launchStatus.value = 'Running key ${effectKey.value}…';
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (scope.isActive) {
        launchStatus.value = 'Completed key ${latestKey.value}';
      }
    },
  );

  sideEffect(() {
    debugPrint('EffectsScreen committed with key ${effectKey.value}');
  });

  return ListView(
    key: const PageStorageKey('effects-screen'),
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'Effects',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text('Commit, cleanup and cooperative async cancellation.'),
      const SizedBox(height: 20),
      SectionCard(
        title: 'LaunchedEffect',
        subtitle: 'Changing the key cancels the old scope and launches again.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(launchStatus.value, key: const ValueKey('launch-status')),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => effectKey.value++,
              icon: const Icon(Icons.restart_alt),
              label: Text('Launch key ${effectKey.value + 1}'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: 'DisposableEffect',
        subtitle:
            'The timer is cancelled automatically when the screen leaves.',
        child: Text('Timer ticks: ${ticks.value}'),
      ),
      const SizedBox(height: 16),
      const SectionCard(
        title: 'SideEffect',
        subtitle: 'Runs after a successful composition commit.',
        child: Text('Open the debug console to observe commits.'),
      ),
    ],
  );
}
