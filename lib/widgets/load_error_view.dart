import 'package:flutter/material.dart';

/// Wird angezeigt, wenn gespeicherte Daten nicht gelesen werden konnten.
///
/// Wichtig: In diesem Zustand speichert der jeweilige Screen nicht mehr. Die
/// defekten Daten bleiben unangetastet in den SharedPreferences liegen, damit
/// sie nicht durch einen leeren Stand überschrieben werden und später noch
/// gerettet werden können.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFF666666), size: 32),
            const SizedBox(height: 16),
            const Text(
              'Gespeicherte Daten konnten nicht gelesen werden.\n'
              'Sie wurden nicht verändert.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 15),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              TextButton(
                onPressed: onRetry,
                child: const Text(
                  'Erneut versuchen',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
