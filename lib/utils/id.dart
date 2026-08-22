import 'dart:math';

/// Erzeugt IDs für neu angelegte Einträge.
///
/// Vorher wurde dafür `DateTime.now().millisecondsSinceEpoch` benutzt. Das
/// kollidiert in zwei Fällen:
///
///  * Zwei Einträge entstehen in derselben Millisekunde (in Widget-Tests der
///    Normalfall).
///  * Die Geräteuhr läuft rückwärts (NTP-Korrektur, manuelle Umstellung) —
///    dann kann ein neuer Eintrag die ID eines älteren erhalten.
///
/// Gleiche IDs führen zu doppelten [Key]s in den Listen-Widgets, und darauf
/// reagiert Flutter mit einer Exception. Deshalb hier: Mikrosekunden-Zeitstempel
/// plus prozessweiter Zähler plus Zufallsanteil.
final Random _random = Random();
int _counter = 0;

String newId() {
  _counter++;
  final ts = DateTime.now().microsecondsSinceEpoch;
  final rnd = _random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0');
  return '$ts-$_counter-$rnd';
}
