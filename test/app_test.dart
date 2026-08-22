import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arise/main.dart';

void main() {
  setUp(() {
    // Ohne Mock-Werte hängt SharedPreferences im Test an der fehlenden
    // Plattform-Implementierung.
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('AriseApp startet und zeigt den Start-Screen', (tester) async {
    await tester.pumpWidget(const AriseApp());
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('App nutzt das dunkle Theme', (tester) async {
    await tester.pumpWidget(const AriseApp());
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.dark);
    expect(app.debugShowCheckedModeBanner, isFalse);
  });
}
