import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le domaine reste en Dart pur', () {
    final files = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.contains('/domain/') && f.path.endsWith('.dart'));
    expect(files, isNotEmpty);

    final allowed = RegExp(
      r"^import '(dart:(async|core|collection|math)|\.\./\.\./\.\./core/error/[a-z_]+\.dart|\.\./\.\./[a-z_]+/domain/[a-z_]+\.dart|[a-z_]+\.dart)';$",
    );
    for (final file in files) {
      for (final line in file.readAsLinesSync()) {
        if (line.startsWith('import ')) {
          expect(allowed.hasMatch(line), isTrue, reason: '${file.path}: $line');
        }
      }
    }
  });

  test('les contrôleurs ne touchent pas au réseau', () {
    final files = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.contains('/presentation/'));
    for (final file in files) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('core/network')), reason: file.path);
      expect(source, isNot(contains('/data/')), reason: file.path);
    }
  });
}
