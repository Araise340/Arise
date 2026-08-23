import 'package:flutter/material.dart';

import '../state/app_data.dart';
import 'start_screen.dart';

/// Ladescreen. Lädt alle Daten vollständig vor, bevor die Oberfläche
/// erscheint, damit später kein Screen mehr nachladen muss.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.data});

  final AppData data;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..forward();

  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    // Alles vorladen. Parallel dazu läuft die Einblendung, damit der
    // Ladescreen nicht hart aufblitzt, wenn die Daten sofort da sind.
    await Future.wait([
      widget.data.loadAll(),
      Future<void>.delayed(const Duration(milliseconds: 650)),
    ]);
    if (!mounted) return;
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) {
      return const StartScreen();
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'ARISE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 8,
                  ),
                ),
                SizedBox(height: 24),
                SizedBox(
                  width: 90,
                  child: LinearProgressIndicator(
                    minHeight: 1,
                    backgroundColor: Color(0xFF1E1E1E),
                    valueColor: AlwaysStoppedAnimation(Colors.white24),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
