import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Sichert die Vorlade-Architektur ab.
///
/// Die Screens sollen ihre Daten ausschließlich aus dem zentralen [AppData]
/// beziehen. Legt ein Screen sich wieder einen eigenen Storage-Service an,
/// lädt er beim Öffnen erneut — und genau das erzeugte den sichtbaren
/// Neuaufbau beim Seitenwechsel. Die Verhaltenstests können das nicht
/// erkennen, weil ein solcher Screen am zentralen Speicher vorbeiliest.
void main() {
  final screenDir = Directory('lib/screens');

  test('kein Screen legt sich einen eigenen Storage-Service an', () {
    final treffer = <String>[];

    for (final f in screenDir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final quelle = f.readAsStringSync();
      final zeilen = quelle.split('\n');
      for (var i = 0; i < zeilen.length; i++) {
        if (RegExp(r'\b\w*StorageService\(\)').hasMatch(zeilen[i])) {
          treffer.add('${f.path}:${i + 1}: ${zeilen[i].trim()}');
        }
      }
    }

    expect(
      treffer,
      isEmpty,
      reason:
          'Diese Stellen laden am zentralen Speicher vorbei:\n'
          '${treffer.join('\n')}',
    );
  });

  test('kein Screen hält eigene Lade-Flags', () {
    final treffer = <String>[];

    for (final f in screenDir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('splash_screen.dart')) continue; // lädt bewusst
      final quelle = f.readAsStringSync();
      if (RegExp(r'bool\s+_loading\s*=').hasMatch(quelle)) {
        treffer.add(f.path);
      }
    }

    expect(
      treffer,
      isEmpty,
      reason: 'Diese Screens laden noch selbst nach:\n${treffer.join('\n')}',
    );
  });
}
