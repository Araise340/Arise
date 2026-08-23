import 'package:flutter/widgets.dart';

import 'app_data.dart';

/// Reicht den [AppData]-Speicher durch den Widget-Baum.
///
/// Screens holen sich die Daten mit `AppScope.of(context)` und werden bei
/// Änderungen automatisch neu gebaut.
class AppScope extends InheritedNotifier<AppData> {
  const AppScope({super.key, required AppData data, required super.child})
    : super(notifier: data);

  static AppData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope fehlt über diesem Widget');
    return scope!.notifier!;
  }
}
