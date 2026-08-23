import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
import 'state/app_data.dart';
import 'state/app_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Seit Android 15 zeichnet das System seine Leisten immer über die App
  // (Edge-to-Edge ist erzwungen, ab API 36 gibt es kein Opt-out mehr). Wir
  // schalten es deshalb bewusst überall ein, damit sich alle Versionen gleich
  // verhalten, und machen beide Leisten transparent. Den freizuhaltenden
  // Platz berücksichtigen die Screens über SafeArea.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );
  runApp(const AriseApp());
}

class AriseApp extends StatefulWidget {
  const AriseApp({super.key, this.data});

  /// Erlaubt es Tests, einen vorbereiteten Speicher einzusetzen.
  final AppData? data;

  @override
  State<AriseApp> createState() => _AriseAppState();
}

class _AriseAppState extends State<AriseApp> {
  late final AppData _data = widget.data ?? AppData();

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Der Scope muss ÜBER der MaterialApp liegen. Läge er in `home:`, wären
    // gepushte Routen keine Nachfahren und fänden den Speicher nicht.
    return AppScope(
      data: _data,
      child: MaterialApp(
        title: 'Arise',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: Colors.black,
          colorScheme: const ColorScheme.dark(
            primary: Colors.white,
            onPrimary: Colors.black,
            surface: Color(0xFF111111),
            onSurface: Colors.white,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
            iconTheme: IconThemeData(color: Colors.white),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
          ),
          dividerColor: const Color(0xFF1E1E1E),
          // Einheitlicher, weicher Übergang auf allen Plattformen. Ohne das
          // nutzt Android eine Aufwärtsbewegung, die zusammen mit dem dunklen
          // Hintergrund wie ein Neuaufbau der Seite wirkt.
          pageTransitionsTheme: PageTransitionsTheme(
            builders: {
              for (final platform in TargetPlatform.values)
                platform: const FadeForwardsPageTransitionsBuilder(),
            },
          ),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Colors.white),
            bodyMedium: TextStyle(color: Colors.white70),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
            labelStyle: TextStyle(color: Colors.white54),
            hintStyle: TextStyle(color: Colors.white24),
          ),
          dialogTheme: const DialogThemeData(
            backgroundColor: Color(0xFF111111),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            contentTextStyle: TextStyle(color: Colors.white70),
          ),
        ),
        home: SplashScreen(data: _data),
      ),
    );
  }
}
