import 'package:composable_annotation/composable_annotation.dart';
import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter/material.dart';

import 'screens/controllers_screen.dart';
import 'screens/custom_patterns_screen.dart';
import 'screens/effects_screen.dart';
import 'screens/state_screen.dart';

part 'main.g.dart';

void main() {
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: SampleHome()),
  );
}

@composable
Widget sampleHome() {
  final selectedIndex = rememberState(0);

  return Scaffold(
    appBar: AppBar(title: const Text('Composable Flutter')),
    body: IndexedStack(
      index: selectedIndex.value,
      children: const [
        StateScreen(),
        ControllersScreen(),
        EffectsScreen(),
        CustomPatternsScreen(),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selectedIndex.value,
      onDestinationSelected: (index) => selectedIndex.value = index,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.data_object), label: 'State'),
        NavigationDestination(icon: Icon(Icons.tune), label: 'Controllers'),
        NavigationDestination(icon: Icon(Icons.bolt), label: 'Effects'),
        NavigationDestination(icon: Icon(Icons.extension), label: 'Patterns'),
      ],
    ),
  );
}
