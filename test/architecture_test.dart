import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the project's structural rules so they cannot erode quietly.
void main() {
  final dartFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();

  /// Source with `//` comments removed, so prose that merely mentions a
  /// forbidden API does not trip the checks.
  String code(File file) => file
      .readAsLinesSync()
      .map((line) => line.replaceFirst(RegExp(r'//.*$'), ''))
      .join('\n');

  test('lib contains source files to check', () {
    expect(dartFiles.length, greaterThan(50));
  });

  test('state is managed with Cubits only: no setState anywhere', () {
    final offenders = [
      for (final file in dartFiles)
        if (RegExp(r'\bsetState\s*\(').hasMatch(code(file))) file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('no StatefulBuilder or Bloc event classes sneak in', () {
    final offenders = [
      for (final file in dartFiles)
        if (RegExp(r'\bStatefulBuilder\b|extends\s+Bloc<').hasMatch(code(file)))
          file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('domain layer stays free of Flutter and data-layer imports', () {
    final offenders = <String>[];
    for (final file in dartFiles.where((f) => f.path.contains('/domain/'))) {
      final source = file.readAsStringSync();
      final importsFlutter = RegExp(
        r"import 'package:flutter(_bloc)?/",
      ).hasMatch(source);
      final importsData = source.contains('/data/');
      final importsPresentation = source.contains('/presentation/');
      if (importsFlutter || importsData || importsPresentation) {
        offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty);
  });

  test('presentation never reaches into a data source or model directly', () {
    final offenders = <String>[];
    for (final file in dartFiles.where(
      (f) => f.path.contains('/presentation/'),
    )) {
      final source = file.readAsStringSync();
      if (RegExp(r"import '[^']*/data/(datasource|models)/").hasMatch(source)) {
        offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty);
  });
}
