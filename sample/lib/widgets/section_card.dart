import 'package:composable_annotation/composable_annotation.dart';
import 'package:composable_flutter/composable_flutter.dart';
import 'package:flutter/material.dart';

part 'section_card.g.dart';

@composable
Widget sectionCard(
  BuildContext context, {
  Key? key,
  required String title,
  required String subtitle,
  required Widget child,
}) {
  return Card(
    key: key,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  );
}
