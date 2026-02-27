import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'notes_screen.dart';
import 'dreams_screen.dart';
import 'habits_screen.dart';
import 'business_screen.dart';
import 'todos_screen.dart';
import 'calendar_screen.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  static const _months = [
    'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni',
    'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember',
  ];

  static const _days = [
    'Montag', 'Dienstag', 'Mittwoch', 'Donnerstag',
    'Freitag', 'Samstag', 'Sonntag',
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayName = _days[now.weekday - 1];
    final dateStr = '$dayName, ${now.day}. ${_months[now.month - 1]}';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 44, 28, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ARISE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _NavCard(
                    label: 'TO-DO',
                    subtitle: 'Tägliche Aufgaben',
                    icon: Icons.checklist_outlined,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const TodosScreen())),
                  ),
                  const SizedBox(height: 12),
                  _NavCard(
                    label: 'TRAINING',
                    subtitle: 'Kategorien & Übungen',
                    icon: Icons.fitness_center_outlined,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const HomeScreen())),
                  ),
                  const SizedBox(height: 12),
                  _NavCard(
                    label: 'NOTIZEN',
                    subtitle: 'Gedanken & Pläne',
                    icon: Icons.edit_note_outlined,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const NotesScreen())),
                  ),
                  const SizedBox(height: 12),
                  _NavCard(
                    label: 'KALENDER',
                    subtitle: 'Termine & Einträge',
                    icon: Icons.calendar_month_outlined,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const CalendarScreen())),
                  ),
                  const SizedBox(height: 12),
                  _NavCard(
                    label: 'BUSINESS',
                    subtitle: 'Ideen & Projekte',
                    icon: Icons.lightbulb_outline,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const BusinessScreen())),
                  ),
                  const SizedBox(height: 12),
                  _NavCard(
                    label: 'HABITS',
                    subtitle: 'Tägliche Gewohnheiten',
                    icon: Icons.check_circle_outline,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const HabitsScreen())),
                  ),
                  const SizedBox(height: 12),
                  _NavCard(
                    label: 'TRÄUME',
                    subtitle: 'Tägliches Traumtagebuch',
                    icon: Icons.nights_stay_outlined,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const DreamsScreen())),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        splashColor: Colors.white.withValues(alpha: 0.04),
        highlightColor: Colors.white.withValues(alpha: 0.02),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF2A2A2A)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white54, size: 20),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
