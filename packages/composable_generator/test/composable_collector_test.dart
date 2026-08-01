import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:build/build.dart';
import 'package:composable_generator/composable_generator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:source_gen/source_gen.dart';

/// Resolves in-memory source through the real analyzer, without depending on
/// `build_test` (incompatible today with this package's `analyzer` version;
/// see the review note for details). Each call writes a throwaway fixture
/// under [_fixtureDir] and deletes it immediately after resolution.
///
/// `flutter test` runs fixtures through `flutter_tester`, not a plain `dart`
/// executable, so [Platform.resolvedExecutable] can't be used to locate the
/// Dart SDK the way analyzer's zero-config helpers expect. `FLUTTER_ROOT`,
/// which the `flutter` tool always sets for its test subprocess, points at
/// the same Flutter SDK checkout that bundles the matching `dart-sdk/`.
void main() {
  final fixtureDir = Directory('test/.fixtures');
  var fixtureCounter = 0;

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) {
    throw StateError(
      'FLUTTER_ROOT is not set; run this suite through `fvm flutter test`.',
    );
  }
  final sdkPath = '$flutterRoot/bin/cache/dart-sdk';

  setUpAll(() => fixtureDir.createSync(recursive: true));
  tearDownAll(() {
    if (fixtureDir.existsSync()) {
      fixtureDir.deleteSync(recursive: true);
    }
  });

  Future<LibraryReader> resolveLibrary(String source) async {
    final file = File('${fixtureDir.path}/fixture_${fixtureCounter++}.dart');
    file.writeAsStringSync(source);

    try {
      final collection = AnalysisContextCollection(
        includedPaths: [file.absolute.path],
        sdkPath: sdkPath,
      );
      try {
        final context = collection.contextFor(file.absolute.path);
        final result = await context.currentSession.getResolvedUnit(
          file.absolute.path,
        );
        if (result is! ResolvedUnitResult) {
          fail('Failed to resolve fixture source:\n$source');
        }
        return LibraryReader(result.libraryElement);
      } finally {
        await collection.dispose();
      }
    } finally {
      file.deleteSync();
    }
  }

  Iterable<ComposableConfig> collect(LibraryReader library) {
    return ComposableCollector().collect(library, _UnusedBuildStep());
  }

  test('collects a composable function into a config', () async {
    final library = await resolveLibrary('''
import 'package:composable_annotation/composable_annotation.dart';
import 'package:flutter/widgets.dart';

@composable
Widget counter({Key? key, required int value}) {
  return const Placeholder();
}
''');

    final configs = collect(library).toList();

    expect(configs, hasLength(1));
    final config = configs.single;
    expect(config.functionName, 'counter');
    expect(config.className, 'Counter');
    expect(config.parameters.map((parameter) => parameter.name), [
      'key',
      'value',
    ]);

    final valueParameter = config.parameters.singleWhere(
      (parameter) => parameter.name == 'value',
    );
    expect(valueParameter.isRequired, isTrue);
    expect(valueParameter.isKey, isFalse);

    final keyParameter = config.parameters.singleWhere(
      (parameter) => parameter.name == 'key',
    );
    expect(keyParameter.isKey, isTrue);
  });

  test('rejects a composable function that does not return Widget', () async {
    final library = await resolveLibrary('''
import 'package:composable_annotation/composable_annotation.dart';

@composable
int notAWidget() => 0;
''');

    expect(
      () => collect(library).toList(),
      throwsA(isA<InvalidGenerationSourceError>()),
    );
  });

  test('rejects an optional positional parameter', () async {
    final library = await resolveLibrary('''
import 'package:composable_annotation/composable_annotation.dart';
import 'package:flutter/widgets.dart';

@composable
Widget withOptionalPositional([int value = 0]) {
  return const Placeholder();
}
''');

    expect(
      () => collect(library).toList(),
      throwsA(isA<InvalidGenerationSourceError>()),
    );
  });

  test('rejects a class name that already exists in the library', () async {
    final library = await resolveLibrary('''
import 'package:composable_annotation/composable_annotation.dart';
import 'package:flutter/widgets.dart';

class Duplicate {}

@composable
Widget duplicate() {
  return const Placeholder();
}
''');

    expect(
      () => collect(library).toList(),
      throwsA(isA<InvalidGenerationSourceError>()),
    );
  });

  test('rejects a key parameter with the wrong type', () async {
    final library = await resolveLibrary('''
import 'package:composable_annotation/composable_annotation.dart';
import 'package:flutter/widgets.dart';

@composable
Widget wrongKeyType({required String key}) {
  return const Placeholder();
}
''');

    expect(
      () => collect(library).toList(),
      throwsA(isA<InvalidGenerationSourceError>()),
    );
  });

  test('rejects a context parameter with the wrong type', () async {
    final library = await resolveLibrary('''
import 'package:composable_annotation/composable_annotation.dart';
import 'package:flutter/widgets.dart';

@composable
Widget wrongContextType({required String context}) {
  return const Placeholder();
}
''');

    expect(
      () => collect(library).toList(),
      throwsA(isA<InvalidGenerationSourceError>()),
    );
  });
}

/// [ComposableCollector] never reads from its [BuildStep] argument; every
/// member here would throw if that ever changed.
class _UnusedBuildStep implements BuildStep {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('ComposableCollector does not use BuildStep.');
}
