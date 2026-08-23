import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arise/state/app_data.dart';
import 'package:arise/state/app_scope.dart';

/// Baut einen Screen mit vorgeladenem Datenspeicher auf — so, wie ihn die
/// App nach dem Ladescreen betreibt.
///
/// Gibt den Speicher mit zurück, damit Tests den Zustand danach prüfen können.
Future<({Widget widget, AppData data})> withAppData(Widget child) async {
  final data = AppData();
  await data.loadAll();
  return (
    widget: AppScope(
      data: data,
      child: MaterialApp(home: child),
    ),
    data: data,
  );
}

/// Vergrößert das Testfenster, damit auch die unteren Navigationskarten des
/// Start-Screens sichtbar sind. Setzt die Größe nach dem Test zurück.
void useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}
