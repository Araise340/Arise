import 'package:flutter_test/flutter_test.dart';
import 'package:arise/utils/id.dart';

void main() {
  test('IDs sind auch bei schneller Erzeugung eindeutig', () {
    // Genau der Fall, an dem die alte millisecondsSinceEpoch-Variante scheiterte.
    final ids = List.generate(10000, (_) => newId());
    expect(ids.toSet().length, ids.length);
  });

  test('zwei direkt aufeinanderfolgende IDs unterscheiden sich', () {
    expect(newId(), isNot(equals(newId())));
  });

  test('IDs sind nicht leer', () {
    expect(newId(), isNotEmpty);
  });

  test('belegt, warum millisecondsSinceEpoch als ID nicht reicht', () {
    // Der alte Ansatz. In einer engen Schleife fallen viele Aufrufe in
    // dieselbe Millisekunde und liefern damit identische IDs.
    final alt = List.generate(
      10000,
      (_) => DateTime.now().millisecondsSinceEpoch.toString(),
    );
    expect(
      alt.toSet().length,
      lessThan(alt.length),
      reason: 'der alte Ansatz kollidiert nachweislich',
    );

    // newId() hält demselben Muster stand.
    final neu = List.generate(10000, (_) => newId());
    expect(neu.toSet().length, neu.length);
  });
}
