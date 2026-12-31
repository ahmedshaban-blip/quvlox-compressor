import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Gate 3 of the engineering contract, as a test so it cannot be forgotten.
void main() {
  test(
    'no colour literal or Material colour in features, app or core/widgets',
    () {
      final RegExp banned = RegExp(
        r'Color\(0x|Color\.fromARGB|Colors\.[a-zA-Z]',
      );
      final List<String> offenders = <String>[];
      for (final String root in <String>[
        'lib/features',
        'lib/app',
        'lib/core/widgets',
      ]) {
        final Directory dir = Directory(root);
        if (!dir.existsSync()) continue;
        for (final FileSystemEntity entity in dir.listSync(recursive: true)) {
          if (entity is! File || !entity.path.endsWith('.dart')) continue;
          final List<String> lines = entity.readAsLinesSync();
          for (int i = 0; i < lines.length; i++) {
            if (banned.hasMatch(lines[i])) {
              offenders.add('${entity.path}:${i + 1}: ${lines[i].trim()}');
            }
          }
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));
    },
  );

  test('no user-facing string literal in a widget file', () {
    final RegExp literal = RegExp(r"""Text\(\s*['"][^'"]+['"]""");
    final List<String> offenders = <String>[];
    final Directory dir = Directory('lib/app');
    for (final FileSystemEntity entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final List<String> lines = entity.readAsLinesSync();
      for (int i = 0; i < lines.length; i++) {
        if (literal.hasMatch(lines[i])) {
          offenders.add('${entity.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
